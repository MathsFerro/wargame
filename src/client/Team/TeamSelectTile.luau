--!strict
-- Bloco de um time na tela "Choose Your Team": bandeira, nome, jogadores, capturas e a faixa de
-- entrar. O bloco inteiro é o botão; quando o time não aceita a escolha, fica cinza e não reage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = TeamConfig.SelectScreen.Tile

local FLAG_WIDTH = config.PoleSize.X + config.ClothSize.X

export type TeamSettings = typeof(TeamConfig.Teams[1])

type State = {
	_settings: TeamSettings,
	_button: TextButton,
	_border: UIStroke,
	_flagPieces: { Frame },
	_badge: Frame,
	_nameLabel: TextLabel,
	_playersLabel: TextLabel,
	_pips: { Frame },
	_flagsLabel: TextLabel,
	_joinBox: Frame,
	_joinLabel: TextLabel,
	_isAvailable: boolean,
	_playerCount: number,
}

local TeamSelectTile = {}
TeamSelectTile.__index = TeamSelectTile

export type TeamSelectTile = typeof(setmetatable({} :: State, TeamSelectTile))

local function createButton(name: string, parent: Instance): (TextButton, UIStroke)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = UDim2.fromOffset(config.Size.X, config.Size.Y)
	button.BorderSizePixel = 0
	button.Text = ""
	button.Selectable = false
	button.Parent = parent
	SettingsElements.addCorner(button)

	local border = SettingsElements.addBorder(config.BorderColor, button)
	border.Thickness = config.BorderThickness

	return button, border
end

-- Linha de texto centrada, na largura toda do bloco
local function createLine(top: number, height: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel("", config.LineTextSize, parent)
	label.Position = UDim2.fromOffset(0, top)
	label.Size = UDim2.new(1, 0, 0, height)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

-- O pano é uma pilha de faixas: a do meio é a mais comprida, o que dá a ponta da bandeira
local function createCloth(parent: Instance, pieces: { Frame })
	local rowHeight = config.ClothSize.Y / config.ClothRows
	for row = 1, config.ClothRows do
		local middle = (row - 0.5) / config.ClothRows
		local width = config.ClothSize.X * (1 - math.abs(middle * 2 - 1))

		local strip = SettingsElements.createFrame(config.FlagColor, 0, parent)
		strip.Position =
			UDim2.fromOffset(config.PoleSize.X, config.ClothTop + (row - 1) * rowHeight)
		strip.Size = UDim2.fromOffset(width, rowHeight)
		table.insert(pieces, strip)
	end
end

local function createFlag(parent: Instance): { Frame }
	local holder = Instance.new("Frame")
	holder.Name = "Flag"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.new(0.5, 0, 0, config.FlagTop)
	holder.Size = UDim2.fromOffset(FLAG_WIDTH, config.PoleSize.Y)
	holder.Parent = parent

	local pole = SettingsElements.createFrame(config.FlagColor, 0, holder)
	pole.Size = UDim2.fromOffset(config.PoleSize.X, config.PoleSize.Y)

	local pieces = { pole }
	createCloth(holder, pieces)

	return pieces
end

-- Criado depois da bandeira, para ficar por cima dela
local function createBadge(parent: Instance): Frame
	local badge = SettingsElements.createCard(ui.BadgeColor, parent)
	badge.Name = "Badge"
	badge.AnchorPoint = Vector2.new(0.5, 0)
	badge.Position = UDim2.new(0.5, 0, 0, config.BadgeTop)
	badge.Size = UDim2.fromOffset(config.BadgeSize.X, config.BadgeSize.Y)
	badge.Visible = false

	local label = SettingsElements.createLabel(config.LockedText, config.BadgeTextSize, badge)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return badge
end

local function createPips(parent: Instance): { Frame }
	local holder = Instance.new("Frame")
	holder.Name = "Players"
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.fromOffset(config.PipsInset, config.PipsTop)
	holder.Size = UDim2.new(1, -config.PipsInset * 2, 0, config.PipsHeight)
	holder.Parent = parent

	return TileElements.createPips(TeamConfig.MaxPlayersPerTeam, holder)
end

-- Só desenho: quem recebe o toque é o bloco
local function createJoinBox(parent: Instance): (Frame, TextLabel)
	local box = SettingsElements.createCard(ui.HighlightButtonColor, parent)
	box.Name = "Join"
	box.AnchorPoint = Vector2.new(0, 1)
	box.Position = UDim2.new(0, config.JoinInset, 1, -config.JoinInset)
	box.Size = UDim2.new(1, -config.JoinInset * 2, 0, config.JoinHeight)

	local label = SettingsElements.createLabel("", config.JoinTextSize, box)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return box, label
end

local function paintPips(self: TeamSelectTile)
	local filledColor = if self._isAvailable then config.PipColor else ui.MutedTextColor
	local emptyColor = if self._isAvailable then self._settings.MenuDarkColor else ui.TrackColor
	for index, pip in self._pips do
		pip.BackgroundColor3 = if index <= self._playerCount then filledColor else emptyColor
	end
end

local function paintJoinBox(self: TeamSelectTile)
	local isAvailable = self._isAvailable
	local teamTitle = string.upper(self._settings.Name)

	self._joinBox.BackgroundColor3 = if isAvailable
		then ui.HighlightButtonColor
		else ui.DisabledButtonColor
	self._joinLabel.Text = if isAvailable
		then (string.gsub(config.JoinText, "{team}", teamTitle))
		else config.FullText
	self._joinLabel.TextSize = if isAvailable then config.JoinTextSize else config.FullTextSize
	self._joinLabel.TextColor3 = if isAvailable then ui.DarkTextColor else ui.MutedTextColor
end

local function paint(self: TeamSelectTile)
	local isAvailable = self._isAvailable
	local textColor = if isAvailable then menu.TextColor else ui.MutedTextColor

	self._button.Active = isAvailable
	self._button.AutoButtonColor = isAvailable
	self._button.BackgroundColor3 = if isAvailable
		then self._settings.MenuColor
		else config.FullColor
	self._border.Color = if isAvailable then config.BorderColor else ui.BorderColor
	for _, piece in self._flagPieces do
		piece.BackgroundTransparency = if isAvailable then 0 else config.FullFlagTransparency
	end
	self._badge.Visible = not isAvailable
	self._nameLabel.TextColor3 = textColor
	self._playersLabel.TextColor3 = textColor
	self._flagsLabel.TextColor3 = if isAvailable then menu.AccentColor else ui.MutedTextColor
	paintPips(self)
	paintJoinBox(self)
end

-- Nasce liberado, sem jogadores nem capturas
function TeamSelectTile.new(settings: TeamSettings, parent: Instance): TeamSelectTile
	local button, border = createButton(settings.Name, parent)

	local nameLabel = createLine(config.NameTop, config.NameHeight, button)
	nameLabel.FontFace = menu.TitleFont
	nameLabel.Text = string.upper(settings.Name)
	nameLabel.TextSize = config.NameTextSize

	local joinBox, joinLabel = createJoinBox(button)
	local self = setmetatable({
		_settings = settings,
		_button = button,
		_border = border,
		_flagPieces = createFlag(button),
		_badge = createBadge(button),
		_nameLabel = nameLabel,
		_playersLabel = createLine(config.PlayersTop, config.LineHeight, button),
		_pips = createPips(button),
		_flagsLabel = createLine(config.FlagsTop, config.LineHeight, button),
		_joinBox = joinBox,
		_joinLabel = joinLabel,
		_isAvailable = true,
		_playerCount = 0,
	}, TeamSelectTile)

	self:setPlayerCount(0)
	self:setCaptures(0)
	paint(self)

	return self
end

-- x: da esquerda do conjunto até o bloco; y: do alto
function TeamSelectTile.place(self: TeamSelectTile, x: number, y: number)
	self._button.Position = UDim2.fromOffset(x, y)
end

function TeamSelectTile.setAvailable(self: TeamSelectTile, isAvailable: boolean)
	if isAvailable == self._isAvailable then
		return
	end

	self._isAvailable = isAvailable
	paint(self)
end

-- Só jogadores: os bots não ocupam vaga
function TeamSelectTile.setPlayerCount(self: TeamSelectTile, count: number)
	local text = string.gsub(config.PlayersText, "{count}", tostring(count))
	self._playerCount = count
	self._playersLabel.Text = (string.gsub(text, "{max}", tostring(TeamConfig.MaxPlayersPerTeam)))
	paintPips(self)
end

function TeamSelectTile.setCaptures(self: TeamSelectTile, captures: number)
	local text = string.gsub(config.FlagsText, "{count}", tostring(captures))
	self._flagsLabel.Text = (string.gsub(text, "{limit}", tostring(MatchConfig.CaptureLimit)))
end

function TeamSelectTile.onActivated(self: TeamSelectTile, callback: () -> ()): RBXScriptConnection
	return self._button.Activated:Connect(callback)
end

return TeamSelectTile
