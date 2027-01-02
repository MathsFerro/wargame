--!strict
-- Cartão do jogador no Profile: foto do avatar, nome, nível, XP e, no pé, o bloco do próximo
-- desbloqueio, o mesmo do mosaico do loadout.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local LoadoutCatalog = require(script.Parent.Parent.Loadout.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local LoadoutNextUnlockTile = require(script.Parent.Parent.Loadout.LoadoutNextUnlockTile)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ProfileConfig.Panel

-- Empilhados de cima para baixo, a partir da foto
local NAME_TOP = config.Padding + config.AvatarSize + config.TextGap
local LEVEL_TOP = NAME_TOP + config.NameHeight
local BAR_TOP = LEVEL_TOP + config.LevelHeight + config.TextGap
local XP_TOP = BAR_TOP + config.BarHeight + config.TextGap
local NEXT_UNLOCK_HEIGHT = LoadoutConfig.Screen.Mosaic.BottomRowHeight

type State = {
	_levelText: TextLabel,
	_fill: Frame,
	_xpText: TextLabel,
	_nextUnlock: LoadoutNextUnlockTile.LoadoutNextUnlockTile,
}

local ProfilePlayerCard = {}
ProfilePlayerCard.__index = ProfilePlayerCard

export type PlayerCard = typeof(setmetatable({} :: State, ProfilePlayerCard))

local function createAvatar(card: Instance, player: Player)
	local image = Instance.new("ImageLabel")
	image.Name = "Avatar"
	image.AnchorPoint = Vector2.new(0.5, 0)
	image.Position = UDim2.new(0.5, 0, 0, config.Padding)
	image.Size = UDim2.fromOffset(config.AvatarSize, config.AvatarSize)
	image.BackgroundColor3 = ui.PreviewColor
	image.BorderSizePixel = 0
	image.Image = (string.gsub(ProfileConfig.AvatarImage, "{userId}", tostring(player.UserId)))
	image.Parent = card
	SettingsElements.addCorner(image)
	SettingsElements.addBorder(ui.BorderColor, image)
end

-- Uma linha no centro da largura do cartão
local function createLine(textSize: number, top: number, height: number, card: Instance): TextLabel
	local label = LoadoutElements.createText({
		textSize = textSize,
		position = UDim2.fromOffset(config.Padding, top),
		size = UDim2.new(1, -config.Padding * 2, 0, height),
	}, card)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

local function createBar(card: Instance): Frame
	local track = SettingsElements.createFrame(ui.TrackColor, 0, card)
	track.Name = "Bar"
	track.Position = UDim2.fromOffset(config.Padding, BAR_TOP)
	track.Size = UDim2.new(1, -config.Padding * 2, 0, config.BarHeight)
	SettingsElements.addBorder(ui.BorderColor, track)

	local fill = SettingsElements.createFrame(menu.AccentColor, 0, track)
	fill.Size = UDim2.fromScale(0, 1)

	return fill
end

-- No pé do cartão, na largura dele
local function createNextUnlock(card: Instance): LoadoutNextUnlockTile.LoadoutNextUnlockTile
	local nextUnlock = LoadoutNextUnlockTile.new(card)
	local tile = nextUnlock:getObject()
	tile.AnchorPoint = Vector2.new(0, 1)
	tile.Position = UDim2.new(0, config.Padding, 1, -config.Padding)
	tile.Size = UDim2.new(1, -config.Padding * 2, 0, NEXT_UNLOCK_HEIGHT)

	return nextUnlock
end

function ProfilePlayerCard.new(parent: Instance, player: Player): PlayerCard
	local card = TileElements.createTile(parent)
	card.Name = "PlayerCard"
	card.Size = UDim2.new(0, config.PlayerWidth, 1, 0)
	local border = card:FindFirstChildOfClass("UIStroke") :: UIStroke
	border.Color = menu.AccentColor
	border.Thickness = config.PlayerBorderThickness

	createAvatar(card, player)
	local name = createLine(config.NameTextSize, NAME_TOP, config.NameHeight, card)
	name.FontFace = menu.TitleFont
	name.Text = player.DisplayName
	local levelText = createLine(config.LevelTextSize, LEVEL_TOP, config.LevelHeight, card)
	levelText.FontFace = menu.TitleFont
	levelText.TextColor3 = menu.AccentColor
	local xpText = createLine(config.XpTextSize, XP_TOP, config.XpHeight, card)
	xpText.TextColor3 = ui.MutedTextColor

	return setmetatable({
		_levelText = levelText,
		_fill = createBar(card),
		_xpText = xpText,
		_nextUnlock = createNextUnlock(card),
	}, ProfilePlayerCard)
end

function ProfilePlayerCard.show(self: PlayerCard, profile: ProfileConfig.Profile)
	local level = string.gsub(ProfileConfig.LevelText, "{level}", tostring(profile.Level))
	self._levelText.Text = level
	self._fill.Size = UDim2.fromScale(math.clamp(profile.XpInLevel / profile.XpToNext, 0, 1), 1)
	self._xpText.Text = LevelModule.formatXp(profile.XpInLevel, profile.XpToNext)
end

-- progress: de 0 a 1, quanto da XP até o nível do item já foi feita. Sem item, o bloco some
function ProfilePlayerCard.showNextUnlock(
	self: PlayerCard,
	item: LoadoutCatalog.Item?,
	progress: number
)
	self._nextUnlock:show(item, progress)
end

function ProfilePlayerCard.Destroy(self: PlayerCard)
	self._nextUnlock:Destroy()
end

return ProfilePlayerCard
