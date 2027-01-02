--!strict
-- Blocos de estatísticas do Profile: os de combate, com o número grande, e as listas com título.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ProfileConfig.Panel

local LIST_ROWS_TOP = config.ListInset + config.ListTitleHeight + config.TextGap

-- O rótulo que recebe o valor de cada estatística
export type Values = { [ProfileConfig.StatId]: TextLabel }

local ProfileElements = {}

-- Número grande em cima e rótulo embaixo
local function createStatTile(stat: ProfileConfig.Stat, parent: Instance): (Frame, TextLabel)
	local tile = TileElements.createTile(parent)
	tile.Name = stat.Id

	-- Encolhe o texto em vez de cortar valores longos
	local value = LoadoutElements.createText({
		textSize = config.ValueMaxTextSize,
		position = UDim2.fromOffset(config.Padding, config.ValueTop),
		size = UDim2.new(1, -config.Padding * 2, 0, config.ValueHeight),
		isTitle = true,
		color = menu.AccentColor,
	}, tile)
	value.TextXAlignment = Enum.TextXAlignment.Center
	value.TextTruncate = Enum.TextTruncate.None
	value.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = config.ValueMaxTextSize
	limit.Parent = value

	local label = LoadoutElements.createText({
		text = stat.Label,
		textSize = config.LabelTextSize,
		position = UDim2.fromOffset(0, config.ValueTop + config.ValueHeight),
		size = UDim2.new(1, 0, 0, config.LabelHeight),
		color = ui.MutedTextColor,
	}, tile)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return tile, value
end

-- Altura da grade com todos os blocos da seção
function ProfileElements.getGridHeight(section: ProfileConfig.Section): number
	local rows = math.ceil(#section.Stats / config.StatColumns)

	return rows * config.StatHeight + (rows - 1) * config.Gap
end

-- Blocos soltos, em colunas iguais, a partir do topo do pai
function ProfileElements.fillGrid(section: ProfileConfig.Section, parent: Instance, values: Values)
	local columns = config.StatColumns
	local gapShare = config.Gap * (columns - 1) / columns
	for index, stat in section.Stats do
		local column = (index - 1) % columns
		local row = (index - 1) // columns
		local tile, value = createStatTile(stat, parent)
		tile.Position = UDim2.new(
			column / columns,
			column * config.Gap / columns,
			0,
			row * (config.StatHeight + config.Gap)
		)
		tile.Size = UDim2.new(1 / columns, -gapShare, 0, config.StatHeight)
		values[stat.Id] = value
	end
end

-- Nome à esquerda e valor à direita, sobre uma faixa escura
local function createRow(stat: ProfileConfig.Stat, parent: Instance): (Frame, TextLabel)
	local row = SettingsElements.createFrame(ui.TrackColor, 0, parent)
	row.Name = stat.Id
	SettingsElements.addCorner(row)

	local padding = config.RowPadding
	local nameFraction = config.RowNameFraction
	LoadoutElements.createText({
		text = stat.Label,
		textSize = config.RowTextSize,
		position = UDim2.fromOffset(padding, 0),
		size = UDim2.new(nameFraction, -padding, 1, 0),
		color = ui.MutedTextColor,
	}, row)

	local value = LoadoutElements.createText({
		textSize = config.RowValueTextSize,
		position = UDim2.fromScale(nameFraction, 0),
		size = UDim2.new(1 - nameFraction, -padding, 1, 0),
		isTitle = true,
	}, row)
	value.TextXAlignment = Enum.TextXAlignment.Right

	return row, value
end

-- Bloco com o título dourado e uma linha por estatística. Quem cria o posiciona
function ProfileElements.createList(
	section: ProfileConfig.Section,
	parent: Instance,
	values: Values
): Frame
	local inset = config.ListInset
	local tile = TileElements.createTile(parent)
	LoadoutElements.createText({
		text = section.Title,
		textSize = config.ListTitleTextSize,
		position = UDim2.fromOffset(inset, inset),
		size = UDim2.new(1, -inset * 2, 0, config.ListTitleHeight),
		isTitle = true,
		color = ui.GoldColor,
	}, tile)

	local rows = Instance.new("Frame")
	rows.Name = "Rows"
	rows.Position = UDim2.fromOffset(inset, LIST_ROWS_TOP)
	rows.Size = UDim2.new(1, -inset * 2, 1, -(LIST_ROWS_TOP + inset))
	rows.BackgroundTransparency = 1
	rows.Parent = tile

	-- Dividem a altura que sobra abaixo do título
	local count = #section.Stats
	local gap = config.RowGap
	for index, stat in section.Stats do
		local row, value = createRow(stat, rows)
		row.Position = UDim2.new(0, 0, (index - 1) / count, (index - 1) * gap / count)
		row.Size = UDim2.new(1, 0, 1 / count, -gap * (count - 1) / count)
		values[stat.Id] = value
	end

	return tile
end

return table.freeze(ProfileElements)
