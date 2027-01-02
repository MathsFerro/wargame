--!strict
-- Faixa de cima do quadro: título e mapa à esquerda e a legenda do modo à direita. O placar e o
-- cronômetro ficam só no HUD. Não tem botão de fechar: no toque, quem fecha é o "X" do canto
-- (MenuButtons).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local ScoreboardConfig = require(ReplicatedStorage.Shared.ScoreboardConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ScoreboardConfig

local CAPTION = string.upper(
	(string.gsub(FlagConfig.Hud.Caption, "{limit}", tostring(MatchConfig.CaptureLimit)))
)

type State = {
	_mapLabel: TextLabel,
}

local ScoreboardHeader = {}
ScoreboardHeader.__index = ScoreboardHeader

export type ScoreboardHeader = typeof(setmetatable({} :: State, ScoreboardHeader))

-- O título e, logo depois dele, o nome do mapa
local function createTitleLine(parent: Instance): TextLabel
	local line = Instance.new("Frame")
	line.Name = "Title"
	line.BackgroundTransparency = 1
	line.Position = UDim2.fromOffset(config.TitleInset, 0)
	line.Size = UDim2.new(1, -config.TitleInset * 2, 0, config.HeaderHeight)
	line.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, config.MapGap)
	layout.Parent = line

	local title = SettingsElements.createLabel(config.Title, config.TitleTextSize, line)
	title.FontFace = menu.TitleFont
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromScale(0, 1)
	title.LayoutOrder = 1

	local mapLabel = SettingsElements.createLabel("", config.MapTextSize, line)
	mapLabel.TextColor3 = ui.MutedTextColor
	mapLabel.AutomaticSize = Enum.AutomaticSize.X
	mapLabel.Size = UDim2.fromScale(0, 1)
	mapLabel.LayoutOrder = 2

	return mapLabel
end

local function createCaption(parent: Instance)
	local caption = SettingsElements.createLabel(CAPTION, config.CaptionTextSize, parent)
	caption.Name = "Caption"
	caption.AnchorPoint = Vector2.new(1, 0)
	caption.Position = UDim2.new(1, -config.TitleInset, 0, 0)
	caption.Size = UDim2.new(0.5, 0, 0, config.HeaderHeight)
	caption.TextColor3 = menu.AccentColor
	caption.TextXAlignment = Enum.TextXAlignment.Right
end

-- parent: a janela do quadro
function ScoreboardHeader.new(parent: Instance): ScoreboardHeader
	createCaption(parent)

	return setmetatable({
		_mapLabel = createTitleLine(parent),
	}, ScoreboardHeader)
end

-- nil enquanto o mapa não chegou ao aparelho
function ScoreboardHeader.setMapName(self: ScoreboardHeader, name: string?)
	self._mapLabel.Text = if name then string.upper(name) else ""
end

return ScoreboardHeader
