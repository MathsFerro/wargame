--!strict
-- Blocos de estatísticas do Profile, sobre as peças do menu de Settings.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ProfileConfig.Panel

export type Section = { frame: Frame, body: Frame }

-- O rótulo que recebe o valor de cada estatística
export type Values = { [ProfileConfig.StatId]: TextLabel }

local ProfileElements = {}

local function createArea(parent: Instance): Frame
	local area = Instance.new("Frame")
	area.BackgroundTransparency = 1
	area.Parent = parent

	return area
end

-- Ocupa a área toda até o limite de altura, e fica no meio dela
local function createCappedArea(maxHeight: number, parent: Instance): Frame
	local area = createArea(parent)
	area.AnchorPoint = Vector2.new(0.5, 0.5)
	area.Position = UDim2.fromScale(0.5, 0.5)
	area.Size = UDim2.fromScale(1, 1)

	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(math.huge, maxHeight)
	limit.Parent = area

	return area
end

-- Bloco com borda e faixa de título
function ProfileElements.createSection(title: string, parent: Instance): Section
	local frame = SettingsElements.createCard(ui.CardColor, parent)
	frame.Name = title

	local header = SettingsElements.createFrame(ui.HeaderColor, 0, frame)
	header.Size = UDim2.new(1, 0, 0, config.TitleHeight)
	local label = SettingsElements.createLabel(title, config.TitleTextSize, header)
	label.Position = UDim2.fromOffset(config.Padding, 0)
	label.Size = UDim2.new(1, -config.Padding * 2, 1, 0)

	local body = createArea(frame)
	body.Position = UDim2.fromOffset(0, config.TitleHeight + config.BodyPadding)
	body.Size = UDim2.new(1, 0, 1, -(config.TitleHeight + config.BodyPadding * 2))

	return { frame = frame, body = body }
end

-- Rótulo em cima e número grande embaixo
local function createCell(stat: ProfileConfig.Stat, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(stat.Label, config.LabelTextSize, parent)
	label.TextColor3 = ui.MutedTextColor
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.Size = UDim2.new(1, 0, 0, config.LabelHeight)

	-- Encolhe o texto em vez de cortar valores longos
	local value = SettingsElements.createLabel("", config.ValueMaxTextSize, parent)
	value.FontFace = menu.TitleFont
	value.TextXAlignment = Enum.TextXAlignment.Center
	value.TextScaled = true
	value.Position = UDim2.fromOffset(0, config.LabelHeight)
	value.Size = UDim2.new(1, 0, 1, -config.LabelHeight)

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = config.ValueMaxTextSize
	limit.Parent = value

	return value
end

function ProfileElements.fillGrid(section: ProfileConfig.Section, body: Frame, values: Values)
	local columns = config.CombatColumns
	local rows = math.ceil(#section.Stats / columns)
	for index, stat in section.Stats do
		local slot = createArea(body)
		slot.Position =
			UDim2.fromScale((index - 1) % columns / columns, (index - 1) // columns / rows)
		slot.Size = UDim2.fromScale(1 / columns, 1 / rows)
		values[stat.Id] = createCell(stat, createCappedArea(config.CombatCellMaxHeight, slot))
	end
end

-- Nome à esquerda e valor à direita
local function createRow(stat: ProfileConfig.Stat, parent: Instance): TextLabel
	local name = SettingsElements.createLabel(stat.Label, config.RowTextSize, parent)
	name.TextColor3 = ui.MutedTextColor
	name.Size = UDim2.fromScale(config.RowNameFraction, 1)

	local value = SettingsElements.createLabel("", config.RowTextSize, parent)
	value.FontFace = menu.TitleFont
	value.TextXAlignment = Enum.TextXAlignment.Right
	value.TextTruncate = Enum.TextTruncate.AtEnd
	value.Position = UDim2.fromScale(config.RowNameFraction, 0)
	value.Size = UDim2.fromScale(1 - config.RowNameFraction, 1)

	return value
end

function ProfileElements.fillList(section: ProfileConfig.Section, body: Frame, values: Values)
	local count = #section.Stats
	local list = createCappedArea(config.RowMaxHeight * count, body)
	for index, stat in section.Stats do
		local row = createArea(list)
		row.Position = UDim2.new(0, config.Padding, (index - 1) / count, 0)
		row.Size = UDim2.new(1, -config.Padding * 2, 1 / count, 0)
		values[stat.Id] = createRow(stat, row)
	end
end

return table.freeze(ProfileElements)
