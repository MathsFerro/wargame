--!strict
-- Tela "Choose Your Team": o título e um bloco por time sobre o jogo, abaixo do placar do HUD. Só
-- desenha: quem decide quando aparece, quais times estão liberados e o que cada bloco mostra é o
-- controller.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagHud = require(script.Parent.Parent.Flag.FlagHud)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamSelectTile = require(script.Parent.TeamSelectTile)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = TeamConfig.SelectScreen
local menu = SettingsConfig.Menu

local TILE_SIZE = config.Tile.Size
local TILE_STEP = TILE_SIZE.X + config.Gap
local WIDTH = TILE_STEP * #TeamConfig.Teams - config.Gap
local TILES_TOP = config.TitleSize.Y + config.TitleGap
local MESSAGE_TOP = TILES_TOP + TILE_SIZE.Y + config.MessageGap
local HEIGHT = MESSAGE_TOP + config.MessageHeight

type State = {
	_screen: ScreenGui,
	_tiles: { [string]: TeamSelectTile.TeamSelectTile },
	_messageLabel: TextLabel,
	_connections: { RBXScriptConnection },
}

local TeamSelectScreen = {}
TeamSelectScreen.__index = TeamSelectScreen

export type TeamSelectScreen = typeof(setmetatable({} :: State, TeamSelectScreen))

local function createScreen(): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "TeamSelect"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false

	return screen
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

-- O conjunto inteiro, no tamanho de desenho. O fit o posiciona
local function createContainer(parent: Instance): (Frame, UIScale)
	local container = Instance.new("Frame")
	container.Name = "Set"
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local scale = Instance.new("UIScale")
	scale.Parent = container

	return container, scale
end

-- Cabe entre as reservas dos lados e, nas telas grandes, cresce até a fração da área
local function getScale(areaSize: Vector2): number
	local available = areaSize - Vector2.new(config.SideReserve, config.Margin) * 2
	local roomy = areaSize * config.ScreenFraction
	local fitScale = math.min(available.X / WIDTH, available.Y / HEIGHT)
	local roomyScale = math.min(roomy.X / WIDTH, roomy.Y / HEIGHT)

	return math.min(fitScale, math.max(1, roomyScale))
end

local function createTitle(parent: Instance)
	local box = TileElements.createTile(parent)
	box.Name = "Title"
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Position = UDim2.fromScale(0.5, 0)
	box.Size = UDim2.fromOffset(config.TitleSize.X, config.TitleSize.Y)

	local border = box:FindFirstChildOfClass("UIStroke") :: UIStroke
	border.Color = menu.AccentColor
	border.Thickness = config.TitleBorderThickness

	local label = SettingsElements.createLabel(config.Title, config.TitleTextSize, box)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
end

-- Abaixo dos blocos, vazia até o server recusar uma escolha
local function createMessageLabel(parent: Instance): TextLabel
	local label = SettingsElements.createLabel("", config.MessageTextSize, parent)
	label.Name = "Message"
	label.Position = UDim2.fromOffset(0, MESSAGE_TOP)
	label.Size = UDim2.new(1, 0, 0, config.MessageHeight)
	label.TextColor3 = menu.AccentColor
	label.TextStrokeTransparency = config.MessageStrokeTransparency
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

-- Na ordem do TeamConfig
local function createTiles(parent: Instance): { [string]: TeamSelectTile.TeamSelectTile }
	local tiles = {}
	for index, settings in TeamConfig.Teams do
		local tile = TeamSelectTile.new(settings, parent)
		tile:place((index - 1) * TILE_STEP, TILES_TOP)
		tiles[settings.Name] = tile
	end

	return tiles
end

-- Nasce escondida
function TeamSelectScreen.new(playerGui: Instance): TeamSelectScreen
	local screen = createScreen()
	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })

	local container, scale = createContainer(backdrop)
	createTitle(container)

	-- No centro do que sobra abaixo do placar
	local function fit()
		local screenSize = backdrop.AbsoluteSize
		local top = FlagHud.getBottom(screenSize.Y)
		local areaSize = screenSize - Vector2.new(0, top)
		if areaSize.X <= 0 or areaSize.Y <= 0 then
			return
		end

		scale.Scale = getScale(areaSize)
		container.Position = UDim2.new(0.5, 0, 0, top + areaSize.Y / 2)
	end

	screen.Parent = playerGui
	local connections = {
		backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit),
		-- Chama na hora; depois, o placar também muda de tamanho com a entrada
		ScreenScaleModule.observe(fit),
	}

	return setmetatable({
		_screen = screen,
		_tiles = createTiles(container),
		_messageLabel = createMessageLabel(container),
		_connections = connections,
	}, TeamSelectScreen)
end

function TeamSelectScreen.setVisible(self: TeamSelectScreen, isVisible: boolean)
	-- A recusa de uma abertura anterior não vale para a nova
	if isVisible and not self._screen.Enabled then
		self._messageLabel.Text = ""
	end
	self._screen.Enabled = isVisible
end

function TeamSelectScreen.setAvailable(
	self: TeamSelectScreen,
	teamName: string,
	isAvailable: boolean
)
	self._tiles[teamName]:setAvailable(isAvailable)
end

-- Só jogadores: os bots não ocupam vaga
function TeamSelectScreen.setPlayerCount(self: TeamSelectScreen, teamName: string, count: number)
	self._tiles[teamName]:setPlayerCount(count)
end

function TeamSelectScreen.setCaptures(self: TeamSelectScreen, teamName: string, captures: number)
	self._tiles[teamName]:setCaptures(captures)
end

-- A recusa de uma escolha; vazia, limpa a anterior
function TeamSelectScreen.setMessage(self: TeamSelectScreen, message: string)
	self._messageLabel.Text = message
	if message ~= "" then
		StudioSounds.playPersonal(NotificationConfig.ErrorSoundName)
	end
end

function TeamSelectScreen.onChosen(self: TeamSelectScreen, callback: (teamName: string) -> ())
	for teamName, tile in self._tiles do
		table.insert(
			self._connections,
			tile:onActivated(function()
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
