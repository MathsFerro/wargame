--!strict
-- Janela do quadro: a faixa do título e uma coluna por time. Só desenha e, a não ser que peçam para
-- barrar o toque, ele atravessa: o analógico e o pulo continuam funcionando por baixo dela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScoreboardConfig = require(ReplicatedStorage.Shared.ScoreboardConfig)
local ScoreboardHeader = require(script.Parent.ScoreboardHeader)
local ScoreboardRoster = require(script.Parent.ScoreboardRoster)
local ScoreboardRow = require(script.Parent.ScoreboardRow)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ScoreboardConfig

local TEAM_COUNT = #TeamConfig.Teams
local COLUMNS_TOP = config.HeaderHeight
local COLUMN_HEIGHT = config.RowsTop + TeamConfig.MaxPlayersPerTeam * config.RowHeight
local HEIGHT = COLUMNS_TOP + COLUMN_HEIGHT + config.Padding
-- Da largura da janela saem as margens e os vãos entre as colunas
local COLUMN_WIDTH_OFFSET = -config.Padding * (TEAM_COUNT + 1) / TEAM_COUNT

type Column = {
	border: UIStroke,
	heading: ScoreboardRow.ScoreboardRow,
	rows: { ScoreboardRow.ScoreboardRow },
}

type State = {
	_screen: ScreenGui,
	_touchBlocker: TextButton,
	_header: ScoreboardHeader.ScoreboardHeader,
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

-- A tela menos a faixa do topo, onde ficam o botão do Roblox, os botões de menu e o "X" do canto
local function createArea(screen: ScreenGui): Frame
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Position = UDim2.fromOffset(0, config.TopBand)
	area.Size = UDim2.new(1, 0, 1, -config.TopBand)
	area.Parent = screen

	return area
end

local function createWindow(area: Frame): (Frame, UIScale)
	local window = SettingsElements.createFrame(ui.BodyColor, ui.BodyTransparency, area)
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(config.Width, HEIGHT)
	SettingsElements.addCorner(window)
	SettingsElements.addBorder(menu.AccentColor, window).Thickness = config.BorderThickness

	local scale = Instance.new("UIScale")
	scale.Parent = window

	return window, scale
end

-- index 1 é a coluna da esquerda
local function createColumn(window: Frame, index: number): Column
	local column = SettingsElements.createCard(ui.TrackColor, window)
	column.Name = `Column{index}`
	column.Position = UDim2.new(
		(index - 1) / TEAM_COUNT,
		config.Padding * (1 - (index - 1) / TEAM_COUNT),
		0,
		COLUMNS_TOP
	)
	column.Size = UDim2.new(1 / TEAM_COUNT, COLUMN_WIDTH_OFFSET, 0, COLUMN_HEIGHT)

	local rows = {}
	for row = 1, TeamConfig.MaxPlayersPerTeam do
		rows[row] = ScoreboardRow.new(column, config.RowsTop + (row - 1) * config.RowHeight)
	end

	return {
		border = column:FindFirstChildOfClass("UIStroke") :: UIStroke,
		heading = ScoreboardRow.createHeading(column),
		rows = rows,
	}
end

-- Nunca passa da área: o quadro não fica sob a faixa do topo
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
	local area = createArea(screen)
	local window, scale = createWindow(area)

	local columns = {}
	for index = 1, TEAM_COUNT do
		columns[index] = createColumn(window, index)
	end

	local connection = area:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		fit(area, scale)
	end)
	fit(area, scale)

	return setmetatable({
		_screen = screen,
		_touchBlocker = touchBlocker,
		_header = ScoreboardHeader.new(window),
		_columns = columns,
		_connection = connection,
	}, ScoreboardBoard)
end

-- Os times chegam na ordem das colunas
function ScoreboardBoard.render(self: ScoreboardBoard, teams: { ScoreboardRoster.TeamColumn })
	for index, column in self._columns do
		local team = teams[index]
		column.border.Color = if team.isOwn then config.OwnBorderColor else ui.BorderColor
		column.heading:showTitle(team.title, team.color)

		for row, element in column.rows do
			element:show(team.entries[row])
		end
	end
end

function ScoreboardBoard.setMapName(self: ScoreboardBoard, name: string?)
	self._header:setMapName(name)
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
