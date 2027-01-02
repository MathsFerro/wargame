--!strict
-- Efeito do alerta de bandeira roubada: a sirene repetida, a vinheta vermelha que pulsa a cada
-- toque e o texto, que fica depois de a sirene acabar. Quem decide quando eles começam, param e
-- onde o texto fica é o controller.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local DeathButtonsState = require(script.Parent.Parent.Loadout.DeathButtonsState)
local FlagAlertConfig = require(ReplicatedStorage.Shared.FlagAlertConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)
local createScreenEdges = require(script.Parent.Parent.CombatFeedback.createScreenEdges)

local TEXT = FlagAlertConfig.Text
local VIGNETTE = FlagAlertConfig.Vignette

-- Onde o texto fica. ScoreSlot é o lugar do placar, quando ele está escondido
export type Placement = "BelowScore" | "ScoreSlot" | "Dead"

type State = {
	_textScreen: ScreenGui,
	_label: TextLabel,
	_vignetteScreen: ScreenGui,
	_strength: SpringModule.Spring<number>,
	_sound: Sound?,
	_preloadThread: thread?,
	_playThread: thread?,
	_placement: Placement?,
	_connections: { RBXScriptConnection },
}

local FlagAlert = {}
FlagAlert.__index = FlagAlert

export type FlagAlert = typeof(setmetatable({} :: State, FlagAlert))

local function createScreen(
	name: string,
	insets: Enum.ScreenInsets,
	displayOrder: number,
	playerGui: Instance
): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.ScreenInsets = insets
	screen.DisplayOrder = displayOrder
	screen.Enabled = false
	screen.Parent = playerGui

	return screen
end

local function createLabel(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Size = UDim2.fromOffset(TEXT.Size.X, TEXT.Size.Y)
	label.BackgroundTransparency = 1
	label.FontFace = TEXT.Font
	label.Text = TEXT.Message
	label.TextSize = TEXT.TextSize
	label.TextColor3 = TEXT.TextColor
	label.TextStrokeColor3 = TEXT.StrokeColor
	label.TextStrokeTransparency = TEXT.StrokeTransparency
	label.Parent = parent

	return label
end

local function createStrength(screen: ScreenGui): SpringModule.Spring<number>
	local edges = createScreenEdges(screen, VIGNETTE.Color, VIGNETTE.EdgeSize)
	local strength = SpringModule.new(0, VIGNETTE.Spring)
	local function apply(value: number)
		for _, frame in edges do
			frame.BackgroundTransparency = 1 - (1 - VIGNETTE.EdgeTransparency) * value
		end
	end
	strength:Bind(apply)
	apply(0)

	return strength
end

-- Com o jogador morto, abaixo da mira ou, se fosse cobrir os botões da tela de morte, abaixo deles
local function findDeadTop(screen: ScreenGui): number
	local scale = ScreenScaleModule.getScale()
	local height = TEXT.Size.Y * scale
	local top = screen.AbsoluteSize.Y * TEXT.DeadVerticalScale - height / 2

	local buttons = DeathButtonsState.getBounds()
	if buttons and top < buttons.bottom and top + height > buttons.top then
		top = buttons.bottom + TEXT.DeathButtonsGap
	end

	-- O contêiner tem o UIScale do HUD
	return top / scale
end

local function place(self: FlagAlert)
	local placement = self._placement
	self._label.Visible = placement ~= nil
	if not placement then
		return
	end

	local top = if placement == "Dead"
		then findDeadTop(self._textScreen)
		elseif placement == "ScoreSlot" then TEXT.ScoreSlotTop
		else TEXT.BelowScoreTop
	self._label.Position = UDim2.new(0.5, 0, 0, top)
end

-- Um só Sound, reiniciado a cada repetição. O Studio pode não o ter
local function getSound(self: FlagAlert): Sound?
	if self._sound then
		return self._sound
	end

	local template = StudioSounds.find(FlagAlertConfig.SoundName)
	if not template then
		return nil
	end

	local sound = StudioSounds.clone(template)
	sound.Parent = SoundService
	self._sound = sound

	return sound
end

-- Carrega a sirene antes da primeira pegada, para o toque não sair cortado. Espera o som chegar
-- ao client; se o Studio não o tiver, o aviso sai no primeiro alerta
local function preloadSound(self: FlagAlert)
	ReplicatedStorage:WaitForChild("Sounds"):WaitForChild(FlagAlertConfig.SoundName)
	local sound = getSound(self)
	if not sound then
		return
	end

	local isLoaded, message = pcall(ContentProvider.PreloadAsync, ContentProvider, { sound })
	if not isLoaded then
		warn(`Sirene não carregada: {message}`)
	end
end

function FlagAlert.new(playerGui: Instance): FlagAlert
	local textScreen =
		createScreen("FlagAlert", Enum.ScreenInsets.DeviceSafeInsets, TEXT.DisplayOrder, playerGui)
	local vignetteScreen =
		createScreen("FlagAlertVignette", Enum.ScreenInsets.None, VIGNETTE.DisplayOrder, playerGui)

	local self = setmetatable({
		_textScreen = textScreen,
		_label = createLabel(ScreenScaleModule.createRoot(textScreen)),
		_vignetteScreen = vignetteScreen,
		_strength = createStrength(vignetteScreen),
		_sound = nil :: Sound?,
		_preloadThread = nil :: thread?,
		_playThread = nil :: thread?,
		_placement = nil :: Placement?,
		_connections = {} :: { RBXScriptConnection },
	}, FlagAlert)

	local function refit()
		place(self)
	end
	self._connections = {
		textScreen:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit),
		ScreenScaleModule.observe(refit),
		DeathButtonsState.onChanged(refit),
	}
	self._preloadThread = task.spawn(preloadSound, self)

	return self
end

local function stopAlarm(self: FlagAlert)
	if self._playThread then
		task.cancel(self._playThread)
		self._playThread = nil
	end
	if self._sound then
		self._sound:Stop()
	end
	self._strength:SetPosition(0)
	self._strength:SetTarget(0)
	self._vignetteScreen.Enabled = false
end

local function playAlarm(self: FlagAlert, sound: Sound?)
	local remaining = FlagAlertConfig.AlarmDuration
	while remaining > 0 do
		local duration = FlagAlertConfig.SilentPulseDuration
		if sound then
			sound:Play()
			-- TimeLength é zero enquanto o áudio não carrega
			if sound.TimeLength > 0 and sound.PlaybackSpeed > 0 then
				duration = sound.TimeLength / sound.PlaybackSpeed
			end
		end

		-- O último toque é cortado no fim do tempo
		local pulse = math.min(duration, remaining)
		remaining -= pulse
		self._strength:SetTarget(1)
		task.wait(pulse / 2)
		self._strength:SetTarget(0)
		task.wait(pulse / 2)
	end

	-- Solta a própria thread antes, para o stopAlarm não tentar cancelá-la
	self._playThread = nil
	stopAlarm(self)
end

-- Tira o texto, a sirene e a vinheta
function FlagAlert.stop(self: FlagAlert)
	stopAlarm(self)
	self._textScreen.Enabled = false
end

-- Só o texto, que fica até o stop
function FlagAlert.showText(self: FlagAlert)
	self._textScreen.Enabled = true
	place(self)
end

-- Sirene e vinheta por um tempo; com elas ativas, recomeça do zero
function FlagAlert.startAlarm(self: FlagAlert)
	stopAlarm(self)
	self._vignetteScreen.Enabled = true
	self._playThread = task.spawn(playAlarm, self, getSound(self))
end

-- nil esconde o texto; a sirene e a vinheta continuam
function FlagAlert.setPlacement(self: FlagAlert, placement: Placement?)
	self._placement = placement
	place(self)
end

function FlagAlert.Destroy(self: FlagAlert)
	self:stop()
	if self._preloadThread then
		task.cancel(self._preloadThread)
		self._preloadThread = nil
	end
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._strength:Destroy()
	if self._sound then
		self._sound:Destroy()
	end
	self._textScreen:Destroy()
	self._vignetteScreen:Destroy()
end

return FlagAlert
