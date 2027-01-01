--!strict
-- Tela "Choose a Team": um quadrado por time sobre o jogo. Só desenha: quem decide quando
-- aparece e quais estão liberados é o controller.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = TeamConfig.SelectScreen
local menu = SettingsConfig.Menu

local WIDTH = config.CardSize * #TeamConfig.Teams + config.CardGap * (#TeamConfig.Teams - 1)
local HEIGHT = config.TitleHeight + config.CardSize + config.NoteHeight

type Card = { button: TextButton, note: TextLabel }

type State = {
	_screen: ScreenGui,
	_cards: { [string]: Card },
	_message: TextLabel,
	_connections: { RBXScriptConnection },
}

local TeamSelectScreen = {}
TeamSelectScreen.__index = TeamSelectScreen

export type TeamSelectScreen = typeof(setmetatable({} :: State, TeamSelectScreen))

local function createText(textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = 0.4
	label.Parent = parent

	return label
end

-- Cobre o jogo: engole toques e cliques e, por ser Modal, solta o cursor
local function createBackdrop(parent: Instance): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = ui.BackdropColor
	backdrop.BackgroundTransparency = config.BackdropTransparency
	backdrop.BorderSizePixel = 0
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.Modal = true
	backdrop.Text = ""
	backdrop.Parent = parent

	return backdrop
end

local function createCard(teamName: string, x: number, parent: Instance): Card
	local button = Instance.new("TextButton")
	button.Name = teamName
	button.Position = UDim2.fromOffset(x, config.TitleHeight)
	button.Size = UDim2.fromOffset(config.CardSize, config.CardSize)
	button.BackgroundColor3 = config.CardColors[teamName]
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = teamName
	button.TextColor3 = menu.TextColor
	button.TextSize = config.CardTextSize
	button.Selectable = false
	button.Parent = parent

	local note = createText(config.NoteTextSize, button)
	note.AnchorPoint = Vector2.new(0, 1)
	note.Position = UDim2.fromScale(0, 1)
	note.Size = UDim2.new(1, 0, 0, config.NoteHeight)
	note.Text = config.LockedText

	return { button = button, note = note }
end

-- Nasce escondida
function TeamSelectScreen.new(playerGui: Instance): TeamSelectScreen
	local screen = Instance.new("ScreenGui")
	screen.Name = "TeamSelect"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false

	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })
	local container = Instance.new("Frame")
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	container.BackgroundTransparency = 1
	container.Parent = backdrop

	local scale = Instance.new("UIScale")
	scale.Parent = container
	local function fit()
		local space = backdrop.AbsoluteSize * config.ScreenFraction
		if space.X > 0 and space.Y > 0 then
			scale.Scale = math.min(space.X / WIDTH, space.Y / HEIGHT)
		end
	end

	local title = createText(config.TitleTextSize, container)
	title.Size = UDim2.new(1, 0, 0, config.TitleHeight)
	title.Text = config.Title

	local cards: { [string]: Card } = {}
	for index, settings in TeamConfig.Teams do
		local x = (index - 1) * (config.CardSize + config.CardGap)
		cards[settings.Name] = createCard(settings.Name, x, container)
	end

	local message = createText(config.NoteTextSize, container)
	message.Position = UDim2.fromOffset(0, config.TitleHeight + config.CardSize)
	message.Size = UDim2.new(1, 0, 0, config.NoteHeight)
	message.Text = ""

	screen.Parent = playerGui
	local fitConnection = backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	return setmetatable({
		_screen = screen,
		_cards = cards,
		_message = message,
		_connections = { fitConnection },
	}, TeamSelectScreen)
end

function TeamSelectScreen.setVisible(self: TeamSelectScreen, isVisible: boolean)
	-- A recusa de uma abertura anterior não vale para a nova
	if isVisible and not self._screen.Enabled then
		self._message.Text = ""
	end
	self._screen.Enabled = isVisible
end

function TeamSelectScreen.setAvailable(
	self: TeamSelectScreen,
	teamName: string,
	isAvailable: boolean
)
	local card = self._cards[teamName]
	card.button.Active = isAvailable
	card.button.AutoButtonColor = isAvailable
	card.button.BackgroundTransparency = if isAvailable
		then config.CardTransparency
		else config.LockedTransparency
	card.button.TextTransparency = if isAvailable then 0 else config.LockedTextTransparency
	card.note.Visible = not isAvailable
end

-- A recusa de uma escolha; vazia, limpa a anterior
function TeamSelectScreen.setMessage(self: TeamSelectScreen, message: string)
	self._message.Text = message
	if message ~= "" then
		StudioSounds.playPersonal(NotificationConfig.ErrorSoundName)
	end
end

function TeamSelectScreen.onChosen(self: TeamSelectScreen, callback: (teamName: string) -> ())
	for teamName, card in self._cards do
		table.insert(
			self._connections,
			card.button.Activated:Connect(function()
				callback(teamName)
			end)
		)
	end
end

function TeamSelectScreen.Destroy(self: TeamSelectScreen)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return TeamSelectScreen
