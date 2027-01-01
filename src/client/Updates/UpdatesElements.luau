--!strict
-- Blocos da aba de novidades, sobre as peças do menu de Settings: o título de cada versão e, abaixo,
-- um bloco por seção, com uma marca por linha.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = UpdatesConfig.Panel

local UpdatesElements = {}

local function getTitleHeight(section: UpdatesConfig.Section): number
	return if section.Title then config.TitleHeight else 0
end

local function getSectionHeight(section: UpdatesConfig.Section): number
	return getTitleHeight(section) + config.BodyPadding * 2 + #section.Lines * config.LineHeight
end

-- De todas as versões, com os vãos e a folga das bordas
function UpdatesElements.getHeight(versions: { UpdatesConfig.Version }): number
	local height = config.ContentPadding * 2
	local blockCount = 0
	for _, version in versions do
		height += config.VersionHeight
		blockCount += 1 + #version.Sections
		for _, section in version.Sections do
			height += getSectionHeight(section)
		end
	end

	return height + math.max(blockCount - 1, 0) * config.ContentGap
end

local function createVersionTitle(version: UpdatesConfig.Version, parent: Instance): TextLabel
	local text = string.gsub(UpdatesConfig.VersionText, "{version}", version.Number)
	local label = SettingsElements.createLabel(text, config.VersionTextSize, parent)
	label.Name = "Version"
	label.FontFace = menu.TitleFont
	label.Size = UDim2.new(1, 0, 0, config.VersionHeight)

	return label
end

local function createTitle(title: string, parent: Instance)
	local header = SettingsElements.createFrame(ui.HeaderColor, 0, parent)
	header.Size = UDim2.new(1, 0, 0, config.TitleHeight)
	local label = SettingsElements.createLabel(title, config.TitleTextSize, header)
	label.Position = UDim2.fromOffset(config.SidePadding, 0)
	label.Size = UDim2.new(1, -config.SidePadding * 2, 1, 0)
end

local function createLine(text: string, top: number, parent: Instance)
	local bullet = SettingsElements.createFrame(menu.AccentColor, 0, parent)
	bullet.AnchorPoint = Vector2.new(0, 0.5)
	bullet.Position = UDim2.fromOffset(config.SidePadding, top + config.LineHeight / 2)
	bullet.Size = UDim2.fromOffset(config.BulletSize, config.BulletSize)

	local left = config.SidePadding + config.BulletSize + config.BulletGap
	local label = SettingsElements.createLabel(text, config.LineTextSize, parent)
	label.Position = UDim2.fromOffset(left, top)
	label.Size = UDim2.new(1, -(left + config.SidePadding), 0, config.LineHeight)
	label.TextTruncate = Enum.TextTruncate.AtEnd
end

local function createSection(section: UpdatesConfig.Section, parent: Instance): Frame
	local card = SettingsElements.createCard(ui.CardColor, parent)
	card.Name = section.Title or "Lines"
	card.Size = UDim2.new(1, 0, 0, getSectionHeight(section))
	if section.Title then
		createTitle(section.Title, card)
	end

	local top = getTitleHeight(section) + config.BodyPadding
	for index, line in section.Lines do
		createLine(line, top + (index - 1) * config.LineHeight, card)
	end

	return card
end

-- Empilhados pelo LayoutOrder, na ordem da config
function UpdatesElements.fill(versions: { UpdatesConfig.Version }, parent: Instance)
	local order = 0
	local function place(block: GuiObject)
		order += 1
		block.LayoutOrder = order
	end

	for _, version in versions do
		place(createVersionTitle(version, parent))
		for _, section in version.Sections do
			place(createSection(section, parent))
		end
	end
end

return table.freeze(UpdatesElements)
