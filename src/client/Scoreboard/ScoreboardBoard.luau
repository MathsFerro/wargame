--!strict
-- Janela do quadro, em duas colunas. Só desenha e, a não ser que peçam para barrar o toque, ele
-- atravessa: o analógico e o pulo continuam funcionando por baixo dela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScoreboardConfig = require(ReplicatedStorage.Shared.ScoreboardConfig)
local ScoreboardRoster = require(script.Parent.ScoreboardRoster)
local ScoreboardRow = require(script.Parent.ScoreboardRow)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ScoreboardConfig

local ROWS_TOP = config.TitleHeight + config.HeadingHeight
local HEIGHT = ROWS_TOP + TeamConfig.MaxPlayersPerTeam * config.RowHeight + config.Padding * 2

type Column = { band: Frame, title: TextLabel, rows: { ScoreboardRow.ScoreboardRow } }

type State = {
	_screen: ScreenGui,
	_touchBlocker: TextButton,
	_columns: { Column },
	_connection: RBXScriptConnection,
}

local ScoreboardBoard = {}
ScoreboardBoard.__index = ScoreboardBoard

export type ScoreboardBoard = typeof(setmetatable({} :: State, ScoreboardBoard))

local function createScreen(parent: Instance): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "Scoreboard"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Os botões da barra do topo ficam numa camada acima, para continuarem acessíveis
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = parent

	return screen
end

-- Um botão invisível é o que impede o toque de chegar às telas de baixo
local function createTouchBlocker(parent: Instance): TextButton
	local blocker = Instance.new("TextButton")
	blocker.Name = "TouchBlocker"
	blocker.Size = UDim2.fromScale(1, 1)
	blocker.BackgroundTransparency = 1
	blocker.AutoButtonColor = false
	blocker.Selectable = false
	blocker.Text = ""
	blocker.Visible = false
	blocker.Parent = parent

	return blocker
end

local function createWindow(area: Frame): (Frame, UIScale)
	local window = SettingsElements.createFrame(ui.BodyColor, ui.BodyTransparency, area)
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(config.Width, HEIGHT)
	SettingsElements.addCorner(window)
	SettingsElements.addBorder(ui.BorderColor, window)

	local scale = Instance.new("UIScale")
	scale.Parent = window

	return window, scale
end

-- A faixa recebe a cor do time, com o nome em branco por cima
local function createTitle(parent: Instance): (Frame, TextLabel)
	local band = SettingsElements.createFrame(ui.HeaderColor, 0, parent)
	band.Size = UDim2.new(1, 0, 0, config.TitleHeight - 2)
	SettingsElements.addCorner(band)

	local title = SettingsElements.createLabel("", config.TitleTextSize, band)
	title.FontFace = menu.TitleFont
	title.Size = UDim2.fromScale(1, 1)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextStrokeTransparency = 0.5

	return band, title
end

-- index 1 é a coluna da esquerda
local function createColumn(window: Frame, index: number): Column
	local column = Instance.new("Frame")
	column.BackgroundTransparency = 1
	column.Position = UDim2.new((index - 1) / 2, config.Padding, 0, config.Padding)
	column.Size = UDim2.new(0.5, -config.Padding * 2, 1, -config.Padding * 2)
	column.Parent = window

	local band, title = createTitle(column)
	ScoreboardRow.createHeading(column, config.TitleHeight)

	local rows = {}
	for row = 1, TeamConfig.MaxPlayersPerTeam do
		rows[row] = ScoreboardRow.new(column, ROWS_TOP + (row - 1) * config.RowHeight)
	end

	return { band = band, title = title, rows = rows }
end

local function fit(area: Frame, scale: UIScale)
	local available = area.AbsoluteSize - Vector2.one * config.Margin * 2
	if available.X <= 0 or available.Y <= 0 then
		return
	end

	scale.Scale = math.min(config.MaxScale, available.X / config.Width, available.Y / HEIGHT)
end

function ScoreboardBoard.new(playerGui: Instance): ScoreboardBoard
	local screen = createScreen(playerGui)
	-- Criado antes da área, para ficar atrás da janela
	local touchBlocker = createTouchBlocker(screen)
	local area = Instance.new("Frame")
	area.BackgroundTransparency = 1
	area.Size = UDim2.fromScale(1, 1)
	area.Parent = screen

	local window, scale = createWindow(area)
	local columns = {}
	for index = 1, #TeamConfig.Teams do
		columns[index] = createColumn(window, index)
	end

	local connection = area:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		fit(area, scale)
	end)
	fit(area, scale)

	return setmetatable({
		_screen = screen,
		_touchBlocker = touchBlocker,
		_columns = columns,
		_connection = connection,
	}, ScoreboardBoard)
end

-- Os times chegam na ordem das colunas
function ScoreboardBoard.render(self: ScoreboardBoard, teams: { ScoreboardRoster.TeamColumn })
	for index, column in self._columns do
		local team = teams[index]
		column.title.Text = team.title
		column.band.BackgroundColor3 = team.color

		for row, element in column.rows do
			element:show(team.entries[row])
		end
	end
end

function ScoreboardBoard.setVisible(self: ScoreboardBoard, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function ScoreboardBoard.setTouchBlocked(self: ScoreboardBoard, isBlocked: boolean)
	self._touchBlocker.Visible = isBlocked
end

function ScoreboardBoard.Destroy(self: ScoreboardBoard)
	self._connection:Disconnect()
	self._screen:Destroy()
end

return ScoreboardBoard
