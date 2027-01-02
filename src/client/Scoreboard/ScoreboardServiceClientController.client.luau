--!strict
-- Entrada do Scoreboard: Tab segurado no teclado, botão que abre e fecha no toque.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local MatchScoreState = require(script.Parent.Parent.Match.MatchScoreState)
local MenuButtons = require(script.Parent.Parent.Hud.MenuButtons)
local ScoreboardBoard = require(script.Parent.ScoreboardBoard)
local ScoreboardButton = require(script.Parent.ScoreboardButton)
local ScoreboardConfig = require(ReplicatedStorage.Shared.ScoreboardConfig)
local ScoreboardRoster = require(script.Parent.ScoreboardRoster)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local board = ScoreboardBoard.new(playerGui)
local button = ScoreboardButton.new(playerGui)

local isOpen = false
local isTouch = false
-- Só há leitura dos times com o quadro aberto
local stopObserving: (() -> ())? = nil

local function render()
	board:render(ScoreboardRoster.read())
	-- O mapa só muda entre as partidas, junto com os times
	board:setMapName(MatchScoreState.getMapName())
end

local function observe()
	stopObserving = ScoreboardRoster.observe(render)
	render()
end

local function stopObservation()
	if stopObserving then
		stopObserving()
		stopObserving = nil
	end
end

-- A tela de loadout tem botões atrás do quadro. Durante o jogo o toque passa, para andar e pular
local function refreshTouchBlock()
	board:setTouchBlocked(isOpen and isTouch and LoadoutScreenState.isOpen())
end

local function setOpen(value: boolean)
	if value == isOpen or (value and SettingsMenuState.isOpen()) then
		return
	end

	isOpen = value
	board:setVisible(value)
	MenuButtons.setScoreboardOpen(value)
	-- Só no toque: no PC o quadro não bloqueia nada
	ActionLock.set("Scoreboard", value and isTouch)
	refreshTouchBlock()

	if value then
		observe()
	else
		stopObservation()
	end
end

TouchInput.observe(function(value: boolean)
	setOpen(false)
	isTouch = value
	button:setVisible(value)
end)

MenuButtons.setScoreboardClose(function()
	setOpen(false)
end)
button:onPressed(function()
	setOpen(not isOpen)
end)

-- isGameProcessed cobre quem está digitando no chat
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if not isGameProcessed and input.KeyCode == ScoreboardConfig.ToggleKey then
		setOpen(true)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == ScoreboardConfig.ToggleKey then
		setOpen(false)
	end
end)
-- Sem o foco, o soltar da tecla não chega
UserInputService.WindowFocusReleased:Connect(function()
	setOpen(false)
end)
LoadoutScreenState.onChanged(refreshTouchBlock)
SettingsMenuState.onChanged(function(isSettingsOpen)
	if isSettingsOpen then
		setOpen(false)
	end
end)
LoadoutScreenState.onOpenedByButton(function()
	setOpen(false)
end)
