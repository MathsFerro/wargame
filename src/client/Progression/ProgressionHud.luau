--!strict
-- Widget de XP e nível no canto superior direito: aparece a cada ganho e some sozinho. Na
-- subida de nível, o aviso ocupa o lugar do texto de XP e o widget brilha. Não captura toques.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ProgressionWidgetElements = require(script.Parent.ProgressionWidgetElements)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local config = ProgressionConfig.Widget

type State = {
	_screen: ScreenGui,
	_xpText: TextLabel,
	_fill: Frame,
	_levelText: TextLabel,
	_glow: SpringModule.Spring<number>,
	_progressText: string,
	_hideThread: thread?,
	_levelUpThread: thread?,
}

local ProgressionHud = {}
ProgressionHud.__index = ProgressionHud

export type ProgressionHud = typeof(setmetatable({} :: State, ProgressionHud))

-- 13037 vira "13,037"
local function formatNumber(value: number): string
	local text = tostring(value)
	local replaced: number
	repeat
		text, replaced = string.gsub(text, "^(%d+)(%d%d%d)", "%1,%2")
	until replaced == 0

	return text
end

local function createContainer(screen: ScreenGui): Frame
	local container = Instance.new("Frame")
	container.AnchorPoint = Vector2.new(1, 0)
	container.Position = UDim2.new(1, -config.Margin, 0, config.Margin)
	container.Size = UDim2.fromOffset(config.Width, config.Height)
	container.BackgroundTransparency = 1
	container.Parent = screen

	return container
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

function ProgressionHud.new(playerGui: Instance): ProgressionHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "Progression"
	screen.ResetOnSpawn = false
	-- A camada do killfeed: acima da tela de loadout e abaixo do Scoreboard
	screen.DisplayOrder = KillFeedConfig.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local container = createContainer(screen)
	-- A ordem de criação é a de desenho: brilho atrás, barra e o losango por cima dela
	local glow = createGlowSpring(container)
	local xpText = ProgressionWidgetElements.createXpText(container)
	local fill = ProgressionWidgetElements.createBar(container)
	local levelText = ProgressionWidgetElements.createLevelDiamond(container)
	screen.Parent = playerGui

	return setmetatable({
		_screen = screen,
		_xpText = xpText,
		_fill = fill,
		_levelText = levelText,
		_glow = glow,
		_progressText = "",
		_hideThread = nil :: thread?,
		_levelUpThread = nil :: thread?,
	}, ProgressionHud)
end

local function cancelHide(self: ProgressionHud)
	if self._hideThread then
		task.cancel(self._hideThread)
		self._hideThread = nil
	end
end

local function cancelLevelUp(self: ProgressionHud)
	if self._levelUpThread then
		task.cancel(self._levelUpThread)
		self._levelUpThread = nil
	end
end

local function announceLevelUp(self: ProgressionHud, level: number)
	cancelLevelUp(self)
	self._xpText.Text = (string.gsub(ProgressionConfig.LevelUp.Text, "{level}", tostring(level)))
	self._glow:SetPosition(1)
	self._glow:SetTarget(0)
	self._levelUpThread = task.delay(ProgressionConfig.LevelUp.Duration, function()
		self._levelUpThread = nil
		self._xpText.Text = self._progressText
	end)
end

-- Um novo ganho reinicia o tempo na tela
function ProgressionHud.show(
	self: ProgressionHud,
	progress: LevelModule.Progress,
	isLevelUp: boolean
)
	local text = string.gsub(config.XpText, "{current}", formatNumber(progress.xpInLevel))
	self._progressText = (string.gsub(text, "{needed}", formatNumber(progress.xpToNext)))
	self._levelText.Text = tostring(progress.level)
	self._fill.Size = UDim2.fromScale(progress.xpInLevel / progress.xpToNext, 1)

	if isLevelUp then
		announceLevelUp(self, progress.level)
	elseif not self._levelUpThread then
		self._xpText.Text = self._progressText
	end

	cancelHide(self)
	self._screen.Enabled = true
	self._hideThread = task.delay(config.Duration, function()
		self._hideThread = nil
		self._screen.Enabled = false
	end)
end

function ProgressionHud.hide(self: ProgressionHud)
	cancelHide(self)
	cancelLevelUp(self)
	self._screen.Enabled = false
end

function ProgressionHud.Destroy(self: ProgressionHud)
	cancelHide(self)
	cancelLevelUp(self)
	self._glow:Destroy()
	self._screen:Destroy()
end

return ProgressionHud
