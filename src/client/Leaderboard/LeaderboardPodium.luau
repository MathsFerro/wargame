--!strict
-- Pódio do ranking: os três primeiros em blocos lado a lado, com o primeiro no meio e mais alto,
-- cada um com a posição, a foto, o nome e o valor. Com menos de três, as vagas que sobram somem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardFormat = require(script.Parent.LeaderboardFormat)
local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LeaderboardConfig.Panel
local colors = LeaderboardConfig.PodiumColors

-- A coluna de cada colocado, da esquerda para a direita: o segundo, o primeiro e o terceiro
local COLUMNS = { 1, 0, 2 }
local COLUMN_COUNT = #COLUMNS
-- Empilhados de cima para baixo, a partir da foto
local NAME_TOP = config.PodiumInset + config.AvatarSize + 2
local VALUE_TOP = NAME_TOP + config.PodiumNameHeight
local DETAIL_TOP = VALUE_TOP + config.PodiumValueHeight

type Slot = {
	frame: Frame,
	border: UIStroke,
	rank: TextLabel,
	avatar: ImageLabel,
	name: TextLabel,
	value: TextLabel,
	detail: TextLabel,
}

type State = {
	frame: Frame, -- quem cria o posiciona
	_slots: { Slot },
}

local LeaderboardPodium = {}
LeaderboardPodium.__index = LeaderboardPodium

export type LeaderboardPodium = typeof(setmetatable({} :: State, LeaderboardPodium))

-- Quantos jogadores o pódio mostra
LeaderboardPodium.Size = #colors

local function createAvatar(frame: Frame): ImageLabel
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.AnchorPoint = Vector2.new(0.5, 0)
	avatar.Position = UDim2.new(0.5, 0, 0, config.PodiumInset)
	avatar.Size = UDim2.fromOffset(config.AvatarSize, config.AvatarSize)
	avatar.BackgroundColor3 = ui.PreviewColor
	avatar.BorderSizePixel = 0
	avatar.Parent = frame
	SettingsElements.addCorner(avatar)

	return avatar
end

-- Uma linha no centro da largura do bloco
local function createLine(textSize: number, top: number, height: number, frame: Frame): TextLabel
	local label = LoadoutElements.createText({
		textSize = textSize,
		position = UDim2.fromOffset(config.PodiumInset, top),
		size = UDim2.new(1, -config.PodiumInset * 2, 0, height),
		isTitle = true,
	}, frame)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

local function createSlot(place: number, parent: Instance): Slot
	local column = COLUMNS[place]
	local top = if place == 1 then 0 else config.PodiumStep
	local gapShare = config.PodiumGap * (COLUMN_COUNT - 1) / COLUMN_COUNT
	local frame = SettingsElements.createFrame(colors[place], 0, parent)
	frame.Name = `Place{place}`
	frame.Position =
		UDim2.new(column / COLUMN_COUNT, column * config.PodiumGap / COLUMN_COUNT, 0, top)
	frame.Size = UDim2.new(1 / COLUMN_COUNT, -gapShare, 1, -top)
	SettingsElements.addCorner(frame)

	local rankSize = config.PodiumRankSize
	local detail =
		createLine(config.PodiumDetailTextSize, DETAIL_TOP, config.PodiumDetailHeight, frame)
	detail.FontFace = menu.Font
	detail.TextColor3 = ui.MutedTextColor

	return {
		frame = frame,
		border = SettingsElements.addBorder(ui.BorderColor, frame),
		rank = LoadoutElements.createText({
			textSize = config.PodiumRankTextSize,
			position = UDim2.fromOffset(config.PodiumInset, config.PodiumInset),
			size = UDim2.fromOffset(rankSize.X, rankSize.Y),
			isTitle = true,
		}, frame),
		avatar = createAvatar(frame),
		name = createLine(config.PodiumNameTextSize, NAME_TOP, config.PodiumNameHeight, frame),
		value = createLine(config.PodiumValueTextSize, VALUE_TOP, config.PodiumValueHeight, frame),
		detail = detail,
	}
end

function LeaderboardPodium.new(parent: Instance): LeaderboardPodium
	local frame = Instance.new("Frame")
	frame.Name = "Podium"
	frame.BackgroundTransparency = 1
	frame.Parent = parent

	local slots: { Slot } = {}
	for place = 1, LeaderboardPodium.Size do
		slots[place] = createSlot(place, frame)
	end

	return setmetatable({ frame = frame, _slots = slots }, LeaderboardPodium)
end

local function getAvatarImage(userId: number): string
	-- Os negativos são os jogadores do teste local, sem conta no Roblox
	if userId <= 0 then
		return ""
	end

	return (string.gsub(LeaderboardConfig.AvatarImage, "{userId}", tostring(userId)))
end

-- A posição mostrada é a da linha: valores iguais dividem a mesma
local function showSlot(
	slot: Slot,
	categoryId: LeaderboardConfig.CategoryId,
	row: LeaderboardConfig.Row
)
	slot.rank.Text = LeaderboardFormat.rank(row.Rank)
	slot.avatar.Image = getAvatarImage(row.UserId)
	slot.name.Text = row.Name
	slot.value.Text = LeaderboardFormat.value(categoryId, row.Value)
	slot.detail.Text = LeaderboardFormat.detail(categoryId, row.Value) or ""
end

-- rows: a lista inteira, da qual só os primeiros entram. O bloco do próprio jogador ganha o
-- contorno de destaque
function LeaderboardPodium.show(
	self: LeaderboardPodium,
	categoryId: LeaderboardConfig.CategoryId,
	rows: { LeaderboardConfig.Row },
	localUserId: number
)
	for place, slot in self._slots do
		local row = rows[place]
		slot.frame.Visible = row ~= nil
		if row then
			local isLocal = row.UserId == localUserId
			slot.border.Color = if isLocal then menu.AccentColor else ui.BorderColor
			showSlot(slot, categoryId, row)
		end
	end
end

return LeaderboardPodium
