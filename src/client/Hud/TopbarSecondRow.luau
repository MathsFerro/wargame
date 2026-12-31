--!strict
-- Em telas estreitas, a fila de botões do topo chega ao placar. Os botões registrados aqui descem
-- então para uma segunda linha, no canto esquerdo, abaixo dos do Roblox. Com o loadout ou o
-- Scoreboard abertos eles voltam ao topo, para não cobrir a janela, e com o Settings aberto a
-- segunda linha some.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local config = UiConfig.TopbarSecondRow
local buttonSize = SettingsConfig.Menu.ButtonSize

type Entry = {
	button: GuiButton,
	screen: ScreenGui, -- com TopbarSafeInsets: começa depois dos botões do Roblox
	slot: number, -- na linha do topo
	index: number, -- na segunda linha, a partir de 0
}

local entries: { Entry } = {}
local lastSlot = 0
local isScoreboardOpen = false
-- Bordas em pixels da tela. nil até o placar ser criado
local safeAreaLeft: number? = nil
local scoreLeft: number? = nil

local function isCrowded(entry: Entry): boolean
	if not scoreLeft then
		return false
	end

	local rowEnd = entry.screen.AbsolutePosition.X
		+ SettingsElements.getTopbarSlotX(lastSlot)
		+ buttonSize

	return rowEnd + config.ScoreMargin > scoreLeft
end

local function placeInTopRow(entry: Entry)
	entry.button.AnchorPoint = Vector2.new(0, 0.5)
	entry.button.Position = UDim2.new(0, SettingsElements.getTopbarSlotX(entry.slot), 0.5, 0)
	entry.button.Visible = true
end

local function placeInSecondRow(entry: Entry)
	local left = (safeAreaLeft or 0) - entry.screen.AbsolutePosition.X
	local x = left + config.Left + entry.index * (buttonSize + config.Gap)
	entry.button.AnchorPoint = Vector2.zero
	entry.button.Position = UDim2.new(0, x, 1, config.Gap)
	entry.button.Visible = not SettingsMenuState.isOpen()
end

local function refresh()
	local isWindowOpen = LoadoutScreenState.isOpen() or isScoreboardOpen
	for _, entry in entries do
		if not isWindowOpen and isCrowded(entry) then
			placeInSecondRow(entry)
		else
			placeInTopRow(entry)
		end
	end
end

local TopbarSecondRow = {}

-- O botão vem do SettingsElements.createTopbarButton e vive enquanto o jogo durar. Na segunda
-- linha, a ordem é a dos slots
function TopbarSecondRow.add(button: GuiButton, slot: number, screen: ScreenGui)
	local entry: Entry = { button = button, screen = screen, slot = slot, index = 0 }
	table.insert(entries, entry)
	table.sort(entries, function(first, second)
		return first.slot < second.slot
	end)
	for position, sorted in entries do
		sorted.index = position - 1
	end
	lastSlot = entries[#entries].slot

	-- Muda com o tamanho da tela e com os botões que o Roblox mostra
	screen:GetPropertyChangedSignal("AbsolutePosition"):Connect(refresh)
	refresh()
end

function TopbarSecondRow.setScoreArea(newSafeAreaLeft: number, newScoreLeft: number)
	safeAreaLeft = newSafeAreaLeft
	scoreLeft = newScoreLeft
	refresh()
end

function TopbarSecondRow.setScoreboardOpen(isOpen: boolean)
	isScoreboardOpen = isOpen
	refresh()
end

LoadoutScreenState.onChanged(refresh)
SettingsMenuState.onChanged(refresh)

return table.freeze(TopbarSecondRow)
