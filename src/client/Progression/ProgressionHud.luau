--!strict
-- Widget de XP e nível no canto superior direito: aparece a cada ganho e some sozinho. Na
-- subida de nível, a barra enche até o fim e só então o nível muda, o widget brilha e avisa quem
-- o criou. Com o "X" de um menu no canto, desvia para a esquerda dele. Não captura toques.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local MenuButtons = require(script.Parent.Parent.Hud.MenuButtons)
local ProgressionBar = require(script.Parent.ProgressionBar)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ProgressionWidgetElements = require(script.Parent.ProgressionWidgetElements)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local config = ProgressionConfig.Widget
local box = UiConfig.HudBox

type State = {
	_screen: ScreenGui,
	_xpText: TextLabel,
	_bar: ProgressionBar.ProgressionBar,
	_levelText: TextLabel,
	_glow: SpringModule.Spring<number>,
	_progress: LevelModule.Progress?, -- o ganho mais recente
	_shownLevel: number, -- o do bloco de nível, que só muda quando a barra enche
	_isFillingLevel: boolean,
	_onLevelUp: (previousLevel: number, level: number) -> (),
	_hideThread: thread?,
	_connections: { RBXScriptConnection },
}

local ProgressionHud = {}
ProgressionHud.__index = ProgressionHud

export type ProgressionHud = typeof(setmetatable({} :: State, ProgressionHud))

-- Alinhado ao topo do placar
local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.AnchorPoint = Vector2.new(1, 0)
	container.Size = UDim2.fromOffset(config.Width, box.Height)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

-- O "X" não segue a escala do HUD: os pixels dele são convertidos para os do contêiner
local function avoidCloseButton(container: Frame): { RBXScriptConnection }
	local reserved = 0
	local function place()
		local offset = config.Margin + reserved / ScreenScaleModule.getScale()
		container.Position = UDim2.new(1, -offset, 0, box.Top)
	end

	return {
		MenuButtons.observeCloseReserve(function(width)
			reserved = width
			place()
		end),
		ScreenScaleModule.observe(place),
	}
end

local function createGlowSpring(parent: Instance): SpringModule.Spring<number>
	local layers = ProgressionWidgetElements.createGlow(parent)
	local glow = SpringModule.new(0, config.Glow.Spring)
	glow:Bind(function(strength)
		for _, layer in layers do
			layer.BackgroundTransparency =
				math.clamp(1 - (1 - config.Glow.Transparency) * strength, 0, 1)
		end
	end)

	return glow
end

function ProgressionHud.new(
	playerGui: Instance,
	onLevelUp: (previousLevel: number, level: number) -> ()
): ProgressionHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "Progression"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- A camada do killfeed: acima da tela de loadout e abaixo do Scoreboard
	screen.DisplayOrder = KillFeedConfig.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local container = createContainer(ScreenScaleModule.createRoot(screen))
	-- O brilho é criado antes, para ficar atrás dos blocos
	local glow = createGlowSpring(container)
	local fill, preview, xpText = ProgressionWidgetElements.createBar(container)
	local levelText = ProgressionWidgetElements.createLevelBox(container)
	screen.Parent = playerGui

	return setmetatable({
		_screen = screen,
		_xpText = xpText,
		_bar = ProgressionBar.new(fill, preview),
		_levelText = levelText,
		_glow = glow,
		_progress = nil :: LevelModule.Progress?,
		_shownLevel = 1,
		_isFillingLevel = false,
		_onLevelUp = onLevelUp,
		_hideThread = nil :: thread?,
		_connections = avoidCloseButton(container),
	}, ProgressionHud)
end

local function cancelHide(self: ProgressionHud)
	if self._hideThread then
		task.cancel(self._hideThread)
		self._hideThread = nil
	end
end

local function scheduleHide(self: ProgressionHud, duration: number)
	cancelHide(self)
	self._hideThread = task.delay(duration, function()
		self._hideThread = nil
		self._screen.Enabled = false
	end)
end

local function getFraction(progress: LevelModule.Progress): number
	return progress.xpInLevel / progress.xpToNext
end

local function showProgress(self: ProgressionHud, progress: LevelModule.Progress)
	self._xpText.Text = LevelModule.formatXp(progress.xpInLevel, progress.xpToNext)
	self._shownLevel = progress.level
	self._levelText.Text = tostring(progress.level)
end

-- A barra cheia esvazia e segue até o que sobrou no nível novo
local function completeLevelUp(self: ProgressionHud)
	local progress = self._progress
	if not progress then
		return
	end

	self._isFillingLevel = false
	local previousLevel = self._shownLevel
	showProgress(self, progress)
	self._glow:SetPosition(1)
	self._glow:SetTarget(0)
	-- A subida acontece depois de a barra encher: o tempo na tela conta de novo daqui
	scheduleHide(self, config.Duration)
	self._bar:setPosition(0)
	self._bar:animateTo(getFraction(progress))
	self._onLevelUp(previousLevel, progress.level)
end

-- Um novo ganho reinicia o tempo na tela
function ProgressionHud.show(
	self: ProgressionHud,
	previous: LevelModule.Progress,
	progress: LevelModule.Progress
)
	-- Fora da tela, a barra parte de onde a XP estava antes do ganho
	if not self._screen.Enabled then
		self._isFillingLevel = false
		showProgress(self, previous)
		self._bar:setPosition(getFraction(previous))
	end
	self._progress = progress

	-- Enchendo para subir de nível, o ganho novo entra quando a barra chegar ao fim
	if not self._isFillingLevel then
		if progress.level > self._shownLevel then
			self._isFillingLevel = true
			self._bar:animateToFull(function()
				completeLevelUp(self)
			end)
		else
			showProgress(self, progress)
			self._bar:animateTo(getFraction(progress))
		end
	end

	self._screen.Enabled = true
	scheduleHide(self, config.Duration)
end

function ProgressionHud.hide(self: ProgressionHud)
	cancelHide(self)
	self._bar:stop()
	self._screen.Enabled = false
end

function ProgressionHud.Destroy(self: ProgressionHud)
	cancelHide(self)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._bar:Destroy()
	self._glow:Destroy()
	self._screen:Destroy()
end

return ProgressionHud
