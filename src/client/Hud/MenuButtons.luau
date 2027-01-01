--!strict
-- Onde ficam os botões de Settings, loadout e Scoreboard. No toque, pequenos e discretos, em
-- coluna no meio da borda esquerda. Com uma janela aberta, e fora do toque, ficam na barra do topo,
-- para não cobrir a janela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local config = UiConfig.MenuButtons
local buttonSize = SettingsConfig.Menu.ButtonSize

type Entry = {
	button: TextButton,
	face: Frame, -- o desenho do botão, menor que a área de toque na coluna
	screen: ScreenGui,
	slot: number, -- de cima para baixo na coluna, da esquerda para a direita no topo
}

local entries: { Entry } = {}
local isTouch = false
local isScoreboardOpen = false

local function paint(entry: Entry, isDiscreet: boolean, faceScale: number)
	local face = entry.face
	face.BackgroundColor3 = if isDiscreet then config.BackgroundColor else UiConfig.HeaderColor
	face.BackgroundTransparency = if isDiscreet then config.BackgroundTransparency else 0
	local border = face:FindFirstChildOfClass("UIStroke") :: UIStroke
	border.Enabled = not isDiscreet
	local scale = face:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = faceScale
end

local function placeInTopBar(entry: Entry)
	local x = SettingsElements.getTopbarSlotX(entry.slot)
	entry.screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	entry.button.Position = UDim2.new(0, x, 0.5, 0)
	entry.button.Size = UDim2.fromOffset(buttonSize, buttonSize)
	paint(entry, false, 1)
end

local function placeInColumn(entry: Entry)
	local hitSize = buttonSize * ScreenScaleModule.getTouchScale(buttonSize)
	local fromMiddle = entry.slot - (config.Count - 1) / 2
	entry.screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	entry.button.Position = UDim2.new(0, config.Left, 0.5, fromMiddle * (hitSize + config.Gap))
	entry.button.Size = UDim2.fromOffset(hitSize, hitSize)
	paint(entry, true, config.VisualSize * ScreenScaleModule.getScale() / buttonSize)
end

local function refresh()
	local isSettingsOpen = SettingsMenuState.isOpen()
	local isLoadoutOpen = LoadoutScreenState.isOpen()
	local isInColumn = isTouch and not (isSettingsOpen or isLoadoutOpen or isScoreboardOpen)
	-- Com o menu de Settings aberto, fica apenas o botão dele, que o fecha. Os outros não agem nessa
	-- hora, e cobririam o botão de resetar
	local isSettingsOnly = isTouch and isSettingsOpen

	for _, entry in entries do
		if isInColumn then
			placeInColumn(entry)
		else
			placeInTopBar(entry)
		end
		entry.button.Visible = not isSettingsOnly or entry.slot == config.SettingsSlot
	end
end

local MenuButtons = {}

-- O botão vem do SettingsElements.createTopbarButton e vive enquanto o jogo durar
function MenuButtons.add(button: TextButton, face: Frame, slot: number, screen: ScreenGui)
	table.insert(entries, { button = button, face = face, screen = screen, slot = slot })
	MenuClickSound.watch(screen)
	refresh()
end

function MenuButtons.setScoreboardOpen(isOpen: boolean)
	isScoreboardOpen = isOpen
	refresh()
end

TouchInput.observe(function(value)
	isTouch = value
	refresh()
end)
ScreenScaleModule.observe(refresh)
LoadoutScreenState.onChanged(refresh)
SettingsMenuState.onChanged(refresh)

return table.freeze(MenuButtons)
