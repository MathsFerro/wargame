--!strict
-- Tela de loading da troca de mapa: cobre o jogo inteiro e mostra a foto e o nome do próximo, com
-- uma barra de progresso.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MapImage = require(script.Parent.MapImage)
local ProgressBar = require(script.Parent.Parent.Hud.ProgressBar)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = MapConfig.Loading
local menu = SettingsConfig.Menu

type State = {
	_screen: ScreenGui,
	_name: TextLabel,
	_bar: ProgressBar.ProgressBar,
	_backdrop: TextButton,
	_image: Instance?,
}

local MapLoadingScreen = {}
MapLoadingScreen.__index = MapLoadingScreen

export type MapLoadingScreen = typeof(setmetatable({} :: State, MapLoadingScreen))

-- offset é a distância do centro da tela ao centro do texto
local function createText(
	textSize: number,
	height: number,
	offset: number,
	parent: Instance
): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(0, 0, 0.5, offset)
	label.Size = UDim2.new(1, 0, 0, height)
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = config.TextStrokeTransparency
	label.ZIndex = 3
	label.Parent = parent

	return label
end

-- Botão sem ação: cobre o jogo, segura os toques e solta o cursor preso em 1ª pessoa
local function createBackdrop(parent: Instance): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = ui.BodyColor
	backdrop.BorderSizePixel = 0
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.Modal = true
	backdrop.Parent = parent

	return backdrop
end

-- Nasce escondida
function MapLoadingScreen.new(playerGui: Instance): MapLoadingScreen
	local screen = Instance.new("ScreenGui")
	screen.Name = "MapLoading"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local backdrop = createBackdrop(screen)
	createText(config.TextSize, config.TextHeight, -config.NameHeight / 2, backdrop).Text =
		config.Text
	local name = createText(config.NameTextSize, config.NameHeight, config.TextHeight / 2, backdrop)
	name.TextColor3 = menu.AccentColor

	local barArea = Instance.new("Frame")
	barArea.AnchorPoint = Vector2.new(0.5, 0)
	barArea.Position = UDim2.new(0.5, 0, 0.5, config.BarOffset)
	barArea.Size = UDim2.fromOffset(config.BarSize.X, config.BarSize.Y)
	barArea.BackgroundTransparency = 1
	barArea.ZIndex = 3
	barArea.Parent = backdrop
	local bar = ProgressBar.new(barArea, UDim2.new(), UDim2.fromScale(1, 1), config.BarColors)
	screen.Parent = playerGui

	return setmetatable(
		{
			_screen = screen,
			_name = name,
			_bar = bar,
			_backdrop = backdrop,
			_image = nil,
		} :: State,
		MapLoadingScreen
	)
end

-- A barra começa vazia
function MapLoadingScreen.show(self: MapLoadingScreen, map: MapConfig.Map)
	if self._image then
		self._image:Destroy()
	end
	self._image = MapImage.create(map, config.VeilTransparency, self._backdrop)
	self._name.Text = string.upper(map.Name)
	self._bar:setFraction(0)
	self._screen.Enabled = true
end

function MapLoadingScreen.setProgress(self: MapLoadingScreen, fraction: number)
	self._bar:setFraction(fraction)
end

function MapLoadingScreen.hide(self: MapLoadingScreen)
	self._screen.Enabled = false
end

function MapLoadingScreen.Destroy(self: MapLoadingScreen)
	self._screen:Destroy()
end

return MapLoadingScreen
