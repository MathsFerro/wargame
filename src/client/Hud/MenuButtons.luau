--!strict
-- Onde ficam os botões de Settings, loadout e Scoreboard. No toque, pequenos e discretos, em
-- coluna no meio da borda esquerda; com um menu aberto eles somem e fica só um "X" no canto superior
-- direito, que o fecha. Fora do toque, ficam na barra do topo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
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
-- nil com o Scoreboard sem registro
local closeScoreboard: (() -> ())? = nil
-- nil quando a tela de loadout não pode ser fechada (morto, só o "Deploy" a fecha)
local closeLoadout: (() -> ())? = nil
-- Com o menu do "CHANGE" aberto, o "X" dele volta ao mosaico: o do canto, que fecha a tela, some
local isLoadoutCloseHidden = false
local closeButton: TextButton? = nil
-- Largura que o "X" ocupa a partir da direita, para o HUD do mesmo canto desviar dele
local CLOSE_RESERVE = UiConfig.Tile.CloseSize + config.CloseMargin
local reservedWidth = 0
local reserveChanged = Instance.new("BindableEvent")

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
	entry.face.Position = UDim2.fromScale(0.5, 0.5)
	paint(entry, false, 1)
end

local function placeInColumn(entry: Entry)
	local hitSize = buttonSize * ScreenScaleModule.getTouchScale(buttonSize)
	local fromMiddle = entry.slot - (config.Count - 1) / 2
	local faceScale = ScreenScaleModule.getScale()
	entry.screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	entry.button.Position = UDim2.new(0, config.Left, 0.5, fromMiddle * (hitSize + config.Gap))
	entry.button.Size = UDim2.fromOffset(hitSize, hitSize)
	entry.face.Position = UDim2.new(0.5, 0, 0.5, -fromMiddle * config.Pull * faceScale)
	paint(entry, true, config.VisualSize * faceScale / buttonSize)
end

-- O que o "X" fecha agora: o menu que está por cima
local function findClose(): (() -> ())?
	if SettingsMenuState.isOpen() then
		return function()
			SettingsMenuState.setOpen(false)
		end
	end
	if isScoreboardOpen then
		return closeScoreboard
	end

	if isLoadoutCloseHidden or not LoadoutScreenState.isOpen() then
		return nil
	end

	return closeLoadout
end

-- Criado no primeiro uso: fica em uma tela própria, acima das janelas
local function getCloseButton(): TextButton
	if closeButton then
		return closeButton
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "MenuCloseButton"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = SettingsConfig.Menu.ButtonDisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local button = TileElements.createCloseButton(screen)
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -config.CloseMargin, 0, config.CloseMargin)
	button.Activated:Connect(function()
		local close = findClose()
		if close then
			close()
		end
	end)
	MenuClickSound.watch(screen)
	closeButton = button

	return button
end

local function refresh()
	local isMenuOpen = SettingsMenuState.isOpen() or LoadoutScreenState.isOpen() or isScoreboardOpen

	for _, entry in entries do
		if isTouch then
			placeInColumn(entry)
		else
			placeInTopBar(entry)
		end
		entry.button.Visible = not (isTouch and isMenuOpen)
	end

	local canClose = isTouch and findClose() ~= nil
	if canClose or closeButton then
		getCloseButton().Visible = canClose
	end

	local width = if canClose then CLOSE_RESERVE else 0
	if width ~= reservedWidth then
		reservedWidth = width
		reserveChanged:Fire()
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

function MenuButtons.setScoreboardClose(close: () -> ())
	closeScoreboard = close
end

-- nil enquanto a tela de loadout não puder ser fechada
function MenuButtons.setLoadoutClose(close: (() -> ())?)
	closeLoadout = close
	refresh()
end

-- Esconde o "X" do canto enquanto a tela de loadout tiver o próprio botão de fechar por cima. Não
-- vale com o Settings ou o Scoreboard abertos, que continuam com o "X" deles
function MenuButtons.setLoadoutCloseHidden(isHidden: boolean)
	isLoadoutCloseHidden = isHidden
	refresh()
end

-- Chama na hora e a cada vez que o "X" aparece ou some, com os pixels que ele ocupa (0 sem ele).
-- Quem chama desfaz a conexão
function MenuButtons.observeCloseReserve(listener: (width: number) -> ()): RBXScriptConnection
	local connection = reserveChanged.Event:Connect(function()
		listener(reservedWidth)
	end)
	listener(reservedWidth)

	return connection
end

TouchInput.observe(function(value)
	isTouch = value
	refresh()
end)
ScreenScaleModule.observe(refresh)
LoadoutScreenState.onChanged(refresh)
SettingsMenuState.onChanged(refresh)

return table.freeze(MenuButtons)
