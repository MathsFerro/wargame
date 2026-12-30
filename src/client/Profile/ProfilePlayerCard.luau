--!strict
-- Cartão do jogador no Profile: foto do avatar, nome, nível e XP.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ProfileConfig.Panel

-- Tudo abaixo da foto, que fica com o resto da altura
local TEXT_HEIGHT = config.NameHeight
	+ config.LevelHeight
	+ config.BarHeight
	+ config.XpHeight
	+ config.TextGap * 3

type State = {
	_levelText: TextLabel,
	_fill: Frame,
	_xpText: TextLabel,
}

local ProfilePlayerCard = {}
ProfilePlayerCard.__index = ProfilePlayerCard

export type PlayerCard = typeof(setmetatable({} :: State, ProfilePlayerCard))

-- Em telas altas, o grupo fica junto no meio do cartão em vez de se espalhar
local function createGroup(card: Instance): Frame
	local group = Instance.new("Frame")
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.new(1, -config.Padding * 2, 1, -config.Padding * 2)
	group.BackgroundTransparency = 1
	group.Parent = card

	local avatarMaxSide = config.PlayerWidth - config.Padding * 2
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(math.huge, avatarMaxSide + config.TextGap + TEXT_HEIGHT)
	limit.Parent = group

	return group
end

local function createAvatar(group: Instance, player: Player)
	local image = Instance.new("ImageLabel")
	image.Name = "Avatar"
	image.AnchorPoint = Vector2.new(0.5, 0)
	image.Position = UDim2.fromScale(0.5, 0)
	image.Size = UDim2.new(1, 0, 1, -(TEXT_HEIGHT + config.TextGap))
	image.BackgroundColor3 = ui.PreviewColor
	image.BorderSizePixel = 0
	image.Image = (string.gsub(ProfileConfig.AvatarImage, "{userId}", tostring(player.UserId)))
	image.Parent = group
	SettingsElements.addCorner(image)
	SettingsElements.addBorder(ui.BorderColor, image)

	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = image
end

-- bottom é a distância até o fim do grupo
local function createLine(
	textSize: number,
	height: number,
	bottom: number,
	group: Instance
): TextLabel
	local label = SettingsElements.createLabel("", textSize, group)
	label.AnchorPoint = Vector2.new(0, 1)
	label.Position = UDim2.new(0, 0, 1, -bottom)
	label.Size = UDim2.new(1, 0, 0, height)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.AtEnd

	return label
end

local function createBar(bottom: number, group: Instance): Frame
	local track = SettingsElements.createFrame(ui.TrackColor, 0, group)
	track.AnchorPoint = Vector2.new(0, 1)
	track.Position = UDim2.new(0, 0, 1, -bottom)
	track.Size = UDim2.new(1, 0, 0, config.BarHeight)
	SettingsElements.addBorder(ui.BorderColor, track)

	local fill = SettingsElements.createFrame(menu.AccentColor, 0, track)
	fill.Size = UDim2.fromScale(0, 1)

	return fill
end

function ProfilePlayerCard.new(parent: Instance, player: Player): PlayerCard
	local card = SettingsElements.createCard(ui.CardColor, parent)
	card.Name = "PlayerCard"
	card.Size = UDim2.new(0, config.PlayerWidth, 1, 0)

	local group = createGroup(card)
	createAvatar(group, player)

	-- Empilhados de baixo para cima
	local barBottom = config.XpHeight + config.TextGap
	local levelBottom = barBottom + config.BarHeight + config.TextGap
	local nameBottom = levelBottom + config.LevelHeight

	local name = createLine(config.NameTextSize, config.NameHeight, nameBottom, group)
	name.FontFace = menu.TitleFont
	name.Text = player.DisplayName
	local levelText = createLine(config.LevelTextSize, config.LevelHeight, levelBottom, group)
	levelText.TextColor3 = menu.AccentColor

	return setmetatable({
		_levelText = levelText,
		_fill = createBar(barBottom, group),
		_xpText = createLine(config.XpTextSize, config.XpHeight, 0, group),
	}, ProfilePlayerCard)
end

function ProfilePlayerCard.show(self: PlayerCard, profile: ProfileConfig.Profile)
	local level = string.gsub(ProfileConfig.LevelText, "{level}", tostring(profile.Level))
	self._levelText.Text = level
	self._fill.Size = UDim2.fromScale(math.clamp(profile.XpInLevel / profile.XpToNext, 0, 1), 1)
	self._xpText.Text = LevelModule.formatXp(profile.XpInLevel, profile.XpToNext)
end

return ProfilePlayerCard
