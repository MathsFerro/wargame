--!strict
-- Peças visuais do Profile, sobre as do menu de Settings: faixa de nível e cartões.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ProfileConfig.Panel

export type LevelBand = { levelText: TextLabel, fill: Frame, xpText: TextLabel }

local ProfileElements = {}

local function createCenteredLabel(textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel("", textSize, parent)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

local function createBar(parent: Instance): Frame
	local left = config.BandPadding * 2 + config.LevelWidth
	local right = config.BandPadding * 2 + config.XpTextWidth
	local track = SettingsElements.createFrame(ui.TrackColor, 0, parent)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, left, 0.5, 0)
	track.Size = UDim2.new(1, -(left + right), 0, config.BarHeight)
	SettingsElements.addBorder(ui.BorderColor, track)

	local fill = SettingsElements.createFrame(menu.AccentColor, 0, track)
	fill.Size = UDim2.fromScale(0, 1)

	return fill
end

function ProfileElements.createLevelBand(parent: Instance): LevelBand
	local band = SettingsElements.createCard(ui.CardColor, parent)
	band.Name = "LevelBand"
	band.Size = UDim2.new(1, 0, 0, config.LevelBandHeight)

	local levelText = SettingsElements.createLabel("", config.LevelTextSize, band)
	levelText.FontFace = menu.TitleFont
	levelText.TextColor3 = menu.AccentColor
	levelText.Position = UDim2.fromOffset(config.BandPadding, 0)
	levelText.Size = UDim2.new(0, config.LevelWidth, 1, 0)

	local xpText = SettingsElements.createLabel("", config.XpTextSize, band)
	xpText.TextXAlignment = Enum.TextXAlignment.Right
	xpText.AnchorPoint = Vector2.new(1, 0)
	xpText.Position = UDim2.new(1, -config.BandPadding, 0, 0)
	xpText.Size = UDim2.new(0, config.XpTextWidth, 1, 0)

	return { levelText = levelText, fill = createBar(band), xpText = xpText }
end

-- Devolve o rótulo do valor. O tamanho do cartão é o da grade
function ProfileElements.createStatCard(card: ProfileConfig.Card, parent: Instance): TextLabel
	local frame = SettingsElements.createCard(ui.CardColor, parent)
	frame.Name = card.Id

	local padding = config.CardPadding
	local label = createCenteredLabel(config.LabelTextSize, frame)
	label.Text = card.Label
	label.TextColor3 = ui.MutedTextColor
	label.TextWrapped = true
	label.Position = UDim2.fromOffset(padding, padding)
	label.Size = UDim2.new(1, -padding * 2, 0, config.LabelHeight)

	-- Encolhe o texto em vez de cortar valores longos
	local top = padding + config.LabelHeight
	local value = createCenteredLabel(config.ValueMaxTextSize, frame)
	value.FontFace = menu.TitleFont
	value.TextScaled = true
	value.Position = UDim2.fromOffset(padding, top)
	value.Size = UDim2.new(1, -padding * 2, 1, -(top + padding))

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = config.ValueMaxTextSize
	limit.Parent = value

	return value
end

return table.freeze(ProfileElements)
