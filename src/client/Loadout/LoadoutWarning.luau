--!strict
-- Aviso de que a troca só vale no próximo nascimento. Com mouse e teclado fica acima da janela;
-- no toque, vai para a barra do topo, ao lado do "X" que fecha a tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local WARNING_TEXT = "⚠ Your loadout will update when you respawn"

type State = {
	_panelLabel: TextLabel,
	_topbarScreen: ScreenGui,
	_touchConnection: RBXScriptConnection?,
	_isVisible: boolean,
	_isTouch: boolean,
}

local LoadoutWarning = {}
LoadoutWarning.__index = LoadoutWarning

export type LoadoutWarning = typeof(setmetatable({} :: State, LoadoutWarning))

local function createLabel(parent: Instance): TextLabel
	local label = SettingsElements.createLabel(WARNING_TEXT, config.WarningTextSize, parent)
	label.Name = "Warning"
	label.FontFace = menu.TitleFont
	label.TextColor3 = config.WarningColor
	label.TextStrokeTransparency = 0
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

local function createPanelLabel(panel: Instance): TextLabel
	local label = createLabel(panel)
	label.Size = UDim2.new(1, 0, 0, config.DeployHeight)
	label.Visible = false

	return label
end

-- A área livre da barra do topo acompanha os botões do Roblox em qualquer aparelho
local function createTopbarScreen(playerGui: Instance): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "LoadoutWarning"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = config.DisplayOrder + 1
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	-- No toque os botões de menu somem com a tela aberta: à direita fica só o "X"
	local left = SettingsElements.getTopbarSlotX(0)
	local rightMargin = UiConfig.Tile.CloseSize + UiConfig.MenuButtons.CloseMargin * 2
	local label = createLabel(screen)
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(0, left, 0.5, 0)
	-- Da altura dos botões, para não descer sobre a janela
	label.Size = UDim2.new(1, -(left + rightMargin), 0, menu.ButtonSize)
	label.TextScaled = true
	label.TextWrapped = true

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = config.WarningMinTextSize
	constraint.MaxTextSize = config.WarningTextSize
	constraint.Parent = label

	return screen
end

local function refresh(self: LoadoutWarning)
	self._panelLabel.Visible = self._isVisible and not self._isTouch
	self._topbarScreen.Enabled = self._isVisible and self._isTouch
end

-- Nasce escondido
function LoadoutWarning.new(playerGui: Instance, panel: Instance): LoadoutWarning
	local self: LoadoutWarning = setmetatable({
		_panelLabel = createPanelLabel(panel),
		_topbarScreen = createTopbarScreen(playerGui),
		_touchConnection = nil :: RBXScriptConnection?,
		_isVisible = false,
		_isTouch = false,
	}, LoadoutWarning)

	self._touchConnection = TouchInput.observe(function(isTouch)
		self._isTouch = isTouch
		refresh(self)
	end)

	return self
end

function LoadoutWarning.setVisible(self: LoadoutWarning, isVisible: boolean)
	self._isVisible = isVisible
	refresh(self)
end

function LoadoutWarning.Destroy(self: LoadoutWarning)
	if self._touchConnection then
		self._touchConnection:Disconnect()
		self._touchConnection = nil
	end
	self._topbarScreen:Destroy()
	self._panelLabel:Destroy()
end

return LoadoutWarning
