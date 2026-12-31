--!strict
-- Botão do quadro para quem joga por toque, na barra do topo, ao lado do do loadout. O ícone é um
-- pódio desenhado por código.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TopbarSecondRow = require(script.Parent.Parent.Hud.TopbarSecondRow)

local menu = SettingsConfig.Menu

local TOPBAR_SLOT = 2 -- o 0 é o do Settings e o 1, o do loadout
local BAR_WIDTH = 7
local BAR_GAP = 2
local BAR_BOTTOM = 11 -- da base do botão
-- Da esquerda para a direita: segundo, primeiro e terceiro lugar
local BAR_HEIGHTS = { 15, 22, 10 }

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local ScoreboardButton = {}
ScoreboardButton.__index = ScoreboardButton

export type ScoreboardButton = typeof(setmetatable({} :: State, ScoreboardButton))

local function drawPodium(parent: Instance)
	for index, height in BAR_HEIGHTS do
		local bar = SettingsElements.createFrame(menu.TextColor, 0, parent)
		local offset = (index - (#BAR_HEIGHTS + 1) / 2) * (BAR_WIDTH + BAR_GAP)
		bar.AnchorPoint = Vector2.new(0.5, 1)
		bar.Position = UDim2.new(0.5, offset, 1, -BAR_BOTTOM)
		bar.Size = UDim2.fromOffset(BAR_WIDTH, height)
	end
end

-- Nasce escondido: quem decide quando aparece é o controller
function ScoreboardButton.new(playerGui: Instance): ScoreboardButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "ScoreboardButton"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.ButtonDisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local button = SettingsElements.createTopbarButton("Scoreboard", TOPBAR_SLOT, screen)
	drawPodium(button)
	TopbarSecondRow.add(button, TOPBAR_SLOT, screen)

	return setmetatable({
		_screen = screen,
		_button = button,
		_connections = {} :: { RBXScriptConnection },
	}, ScoreboardButton)
end

function ScoreboardButton.setVisible(self: ScoreboardButton, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function ScoreboardButton.onPressed(self: ScoreboardButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function ScoreboardButton.Destroy(self: ScoreboardButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return ScoreboardButton
