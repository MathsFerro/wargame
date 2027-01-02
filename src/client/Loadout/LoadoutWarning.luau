--!strict
-- Aviso de que a troca só vale no próximo nascimento, na barra do topo, depois dos botões do Roblox e,
-- no toque, antes do "X" que fecha a tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local WARNING_TEXT = "⚠ Your loadout will update when you respawn"

type State = {
	_screen: ScreenGui,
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

-- A área livre da barra do topo acompanha os botões do Roblox em qualquer aparelho
local function createScreen(playerGui: Instance): ScreenGui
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

-- Nasce escondido
function LoadoutWarning.new(playerGui: Instance): LoadoutWarning
	return setmetatable({ _screen = createScreen(playerGui) }, LoadoutWarning)
end

function LoadoutWarning.setVisible(self: LoadoutWarning, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function LoadoutWarning.Destroy(self: LoadoutWarning)
	self._screen:Destroy()
end

return LoadoutWarning
