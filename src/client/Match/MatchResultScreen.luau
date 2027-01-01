--!strict
-- Resultado da partida, por cima do jogo e da tela de loadout: vitória, derrota ou empate e o
-- placar final, com o próprio time à esquerda como no placar do topo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local MatchResultState = require(script.Parent.MatchResultState)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = MatchConfig.Screen
local menu = SettingsConfig.Menu

local WINDOW_HEIGHT = config.WindowSize.Y + MapConfig.Vote.Height

export type Outcome = "Victory" | "Defeat" | "Draw"

type Score = { box: Frame, number: TextLabel }

type State = {
	_screen: ScreenGui,
	_scale: UIScale,
	_footer: Frame,
	_title: TextLabel,
	_scores: { [string]: Score },
	_reward: TextLabel,
	_connection: RBXScriptConnection,
}

local MatchResultScreen = {}
MatchResultScreen.__index = MatchResultScreen

export type MatchResultScreen = typeof(setmetatable({} :: State, MatchResultScreen))

local function createText(textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = 0.4
	label.Parent = parent

	return label
end

local function createRow(top: number, height: number, parent: Instance): Frame
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(0, top)
	row.Size = UDim2.new(1, 0, 0, height)
	row.BackgroundTransparency = 1
	row.Parent = parent

	return row
end

-- Botão sem ação: escurece o jogo, segura os toques e solta o cursor preso em 1ª pessoa
local function createBackdrop(parent: Instance): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = ui.BackdropColor
	backdrop.BackgroundTransparency = ui.BackdropTransparency
	backdrop.BorderSizePixel = 0
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.Modal = true
	backdrop.Parent = parent

	return backdrop
end

local function createScore(color: Color3, parent: Instance): Score
	local box = SettingsElements.createCard(color:Lerp(Color3.new(), config.BoxShade), parent)
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Size = UDim2.fromOffset(config.BoxSize.X, config.BoxSize.Y)

	return { box = box, number = createText(config.ScoreTextSize, box) }
end

local function createScores(window: Frame): { [string]: Score }
	local row = createRow(config.TitleHeight, config.BoxSize.Y, window)
	createText(config.LabelTextSize, row).Text = config.ScoreLabel

	local scores: { [string]: Score } = {}
	for _, settings in TeamConfig.Teams do
		scores[settings.Name] = createScore(settings.HighlightColor, row)
	end

	return scores
end

-- A janela fica no centro da tela: o que sobra abaixo dela
local function publishFreeArea(screen: ScreenGui, scale: number)
	if not screen.Enabled then
		MatchResultState.setFreeArea(nil)
		return
	end

	local top = screen.AbsolutePosition.Y
	local height = screen.AbsoluteSize.Y
	MatchResultState.setFreeArea({
		top = top + (height + WINDOW_HEIGHT * scale) / 2,
		bottom = top + height,
		width = config.WindowSize.X * scale,
	})
end

-- Nasce escondida: quem decide quando aparece é o controller
function MatchResultScreen.new(playerGui: Instance): MatchResultScreen
	local screen = Instance.new("ScreenGui")
	screen.Name = "MatchResult"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })
	local window = SettingsElements.createCard(ui.BodyColor, backdrop)
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(config.WindowSize.X, WINDOW_HEIGHT)

	local title = createText(config.TitleTextSize, createRow(0, config.TitleHeight, window))
	local scores = createScores(window)

	local rewardTop = config.TitleHeight + config.BoxSize.Y
	local reward = createText(config.LabelTextSize, createRow(rewardTop, config.XpHeight, window))
	reward.TextColor3 = config.XpColor

	local footer = createRow(config.WindowSize.Y, MapConfig.Vote.Height, window)

	local scale = Instance.new("UIScale")
	scale.Parent = window
	local function applyScale()
		scale.Scale = math.clamp(screen.AbsoluteSize.Y / config.ReferenceHeight, 1, config.MaxScale)
		publishFreeArea(screen, scale.Scale)
	end
	screen.Parent = playerGui
	applyScale()

	return setmetatable({
		_screen = screen,
		_scale = scale,
		_footer = footer,
		_title = title,
		_scores = scores,
		_reward = reward,
		_connection = screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyScale),
	}, MatchResultScreen)
end

-- O espaço abaixo do placar, para a votação do próximo mapa
function MatchResultScreen.getFooter(self: MatchResultScreen): Frame
	return self._footer
end

-- A XP do fim da partida, ou nada para quem não a recebeu
function MatchResultScreen.setReward(self: MatchResultScreen, xp: number?)
	self._reward.Text = if xp then (string.gsub(config.XpText, "{xp}", tostring(xp))) else ""
end

-- O próprio time fica à esquerda, com o número entre colchetes
function MatchResultScreen.show(
	self: MatchResultScreen,
	outcome: Outcome,
	captures: { [string]: number },
	ownTeam: string
)
	local appearance = config.Outcomes[outcome]
	self._title.Text = appearance.Text
	self._title.TextColor3 = appearance.Color

	for teamName, score in self._scores do
		local isOwn = teamName == ownTeam
		local count = captures[teamName]
		score.box.Position =
			UDim2.new(0.5, if isOwn then -config.BoxOffset else config.BoxOffset, 0, 0)
		score.number.Text = if isOwn then `[{count}]` else tostring(count)
	end

	self._screen.Enabled = true
	publishFreeArea(self._screen, self._scale.Scale)
end

function MatchResultScreen.hide(self: MatchResultScreen)
	self._screen.Enabled = false
	publishFreeArea(self._screen, self._scale.Scale)
end

function MatchResultScreen.Destroy(self: MatchResultScreen)
	self:hide()
	self._connection:Disconnect()
	self._screen:Destroy()
end

return MatchResultScreen
