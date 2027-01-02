--!strict
-- Blocos da aba de novidades: o título de cada versão depois da primeira e, em colunas, um bloco por
-- seção, com uma marca por linha. O texto quebra, e o bloco tem a altura das linhas dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = UpdatesConfig.Panel

local LINE_LEFT = config.BulletSize + config.BulletGap

local UpdatesElements = {}

-- Empilha os filhos, de cima para baixo, na ordem do LayoutOrder
local function addStack(gap: number, parent: Instance)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = parent
end

-- Na largura do pai, com a altura do conteúdo
local function createAutoFrame(parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent

	return frame
end

function UpdatesElements.formatVersion(version: UpdatesConfig.Version): string
	return (string.gsub(UpdatesConfig.VersionText, "{version}", version.Number))
end

local function createVersionTitle(version: UpdatesConfig.Version, parent: Instance): TextLabel
	local label = LoadoutElements.createText({
		text = UpdatesElements.formatVersion(version),
		textSize = config.VersionTextSize,
		position = UDim2.new(),
		size = UDim2.new(1, 0, 0, config.VersionHeight),
		isTitle = true,
	}, parent)
	label.Name = "Version"

	return label
end

-- A marca e o texto, que quebra em quantas linhas precisar
local function createLine(text: string, order: number, parent: Instance)
	local line = createAutoFrame(parent)
	line.LayoutOrder = order

	local bullet = SettingsElements.createFrame(menu.AccentColor, 0, line)
	bullet.Position = UDim2.fromOffset(0, config.BulletTop)
	bullet.Size = UDim2.fromOffset(config.BulletSize, config.BulletSize)

	local label = SettingsElements.createLabel(text, config.LineTextSize, line)
	label.Position = UDim2.fromOffset(LINE_LEFT, 0)
	label.Size = UDim2.new(1, -LINE_LEFT, 0, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextColor3 = ui.MutedTextColor
end

local function createSection(section: UpdatesConfig.Section, parent: Instance): Frame
	local block = TileElements.createTile(parent)
	block.Name = section.Title or "Lines"
	block.Size = UDim2.fromScale(1, 0)
	block.AutomaticSize = Enum.AutomaticSize.Y
	addStack(config.LineGap, block)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, config.BlockPadding)
	padding.PaddingBottom = UDim.new(0, config.BlockPadding)
	padding.PaddingLeft = UDim.new(0, config.BlockPadding)
	padding.PaddingRight = UDim.new(0, config.BlockPadding)
	padding.Parent = block

	if section.Title then
		LoadoutElements.createText({
			text = section.Title,
			textSize = config.TitleTextSize,
			position = UDim2.new(),
			size = UDim2.new(1, 0, 0, config.TitleHeight),
			isTitle = true,
			color = menu.AccentColor,
		}, block)
	end
	for index, line in section.Lines do
		createLine(line, index, block)
	end

	return block
end

-- Colunas iguais, lado a lado, cada uma com a altura dos blocos dela. Devolve também a faixa que
-- as contém
local function createColumns(parent: Instance): (Frame, { Frame })
	local count = config.Columns
	local gapShare = config.Gap * (count - 1) / count
	local row = createAutoFrame(parent)
	local columns: { Frame } = {}
	for index = 1, count do
		local column = createAutoFrame(row)
		column.Position = UDim2.new((index - 1) / count, (index - 1) * config.Gap / count, 0, 0)
		column.Size = UDim2.new(1 / count, -gapShare, 0, 0)
		addStack(config.Gap, column)
		columns[index] = column
	end

	return row, columns
end

-- Cada seção vai para a coluna com menos linhas até ali, para as colunas ficarem parecidas
local function fillColumns(sections: { UpdatesConfig.Section }, columns: { Frame })
	local lineCounts = table.create(#columns, 0)
	for order, section in sections do
		local shortest = 1
		for index, lineCount in lineCounts do
			if lineCount < lineCounts[shortest] then
				shortest = index
			end
		end

		local block = createSection(section, columns[shortest])
		block.LayoutOrder = order
		lineCounts[shortest] += #section.Lines + (if section.Title then 1 else 0)
	end
end

-- parent empilha os blocos pelo LayoutOrder. A primeira versão não tem título aqui: o número dela
-- fica no bloco da esquerda da aba
function UpdatesElements.fill(versions: { UpdatesConfig.Version }, parent: Instance)
	addStack(config.Gap, parent)
	for index, version in versions do
		local holder = createAutoFrame(parent)
		holder.Name = version.Number
		holder.LayoutOrder = index
		addStack(config.Gap, holder)
		if index > 1 then
			createVersionTitle(version, holder).LayoutOrder = 1
		end

		local row, columns = createColumns(holder)
		row.LayoutOrder = 2
		fillColumns(version.Sections, columns)
	end
end

return table.freeze(UpdatesElements)
