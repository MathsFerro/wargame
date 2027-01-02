--!strict
-- Bloco grande do mosaico, com a arma primária equipada: nome, miniatura, atributos e o "CHANGE"
-- amarelo, que abre a trilha do slot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutChangeButton = require(script.Parent.LoadoutChangeButton)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemPreview = require(script.Parent.LoadoutItemPreview)
local LoadoutStatBars = require(script.Parent.LoadoutStatBars)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen
local mosaic = config.Mosaic

local NAME_TOP = mosaic.LabelTop + mosaic.LabelHeight
local PREVIEW_TOP = NAME_TOP + mosaic.PrimaryNameHeight + mosaic.PreviewGap
-- Da altura do bloco, o que não é da miniatura
local PREVIEW_MARGIN = PREVIEW_TOP + mosaic.Inset
local STATS_HEIGHT = #LoadoutConfig.Stats * mosaic.StatRowHeight
-- Onde começam os atributos e o "CHANGE", à direita da miniatura
local SIDE_LEFT = mosaic.Inset * 2 + mosaic.PrimaryPreviewWidth

type State = {
	_tile: Frame,
	_nameLabel: TextLabel,
	_preview: LoadoutItemPreview.LoadoutItemPreview,
	_stats: LoadoutStatBars.LoadoutStatBars,
	_changeButton: TextButton,
	_connections: { RBXScriptConnection },
}

local LoadoutPrimaryTile = {}
LoadoutPrimaryTile.__index = LoadoutPrimaryTile

export type LoadoutPrimaryTile = typeof(setmetatable({} :: State, LoadoutPrimaryTile))

local function createNameLabel(tile: Instance): TextLabel
	local inset = mosaic.Inset
	LoadoutElements.createText({
		text = config.SlotTitles.Primary,
		textSize = mosaic.LabelTextSize,
		position = UDim2.fromOffset(inset, mosaic.LabelTop),
		size = UDim2.fromOffset(mosaic.PrimaryPreviewWidth, mosaic.LabelHeight),
		color = ui.MutedTextColor,
	}, tile)

	return LoadoutElements.createText({
		textSize = mosaic.PrimaryNameTextSize,
		position = UDim2.fromOffset(inset, NAME_TOP),
		size = UDim2.fromOffset(mosaic.PrimaryPreviewWidth, mosaic.PrimaryNameHeight),
		isTitle = true,
	}, tile)
end

-- A proporção da miniatura em um bloco desta altura
local function getPreviewRatio(height: number): number
	return mosaic.PrimaryPreviewWidth / (height - PREVIEW_MARGIN)
end

local function createPreview(height: number, tile: Instance): LoadoutItemPreview.LoadoutItemPreview
	local preview = LoadoutItemPreview.new(getPreviewRatio(height), tile)
	local holder = preview:getObject()
	holder.Position = UDim2.fromOffset(mosaic.Inset, PREVIEW_TOP)
	holder.Size = UDim2.new(0, mosaic.PrimaryPreviewWidth, 1, -PREVIEW_MARGIN)

	return preview
end

-- No meio do que sobra acima do "CHANGE"
local function createStats(tile: Instance): LoadoutStatBars.LoadoutStatBars
	local area = Instance.new("Frame")
	area.Name = "Stats"
	area.AnchorPoint = Vector2.new(0, 0.5)
	area.Position = UDim2.new(0, SIDE_LEFT, 0.5, -mosaic.ChangeHeight / 2)
	area.Size = UDim2.new(1, -(SIDE_LEFT + mosaic.Inset), 0, STATS_HEIGHT)
	area.BackgroundTransparency = 1
	area.Parent = tile

	return LoadoutStatBars.new({
		rowHeight = mosaic.StatRowHeight,
		barHeight = mosaic.StatBarHeight,
	}, area)
end

local function createChangeButton(tile: Instance): TextButton
	local button = LoadoutChangeButton.create({ isHighlighted = true, hasText = true }, tile)
	button.AnchorPoint = Vector2.new(0, 1)
	button.Position = UDim2.new(0, SIDE_LEFT, 1, -mosaic.Inset)
	button.Size = UDim2.new(1, -(SIDE_LEFT + mosaic.Inset), 0, mosaic.ChangeHeight)

	return button
end

-- height: medida de desenho do bloco. Quem cria o posiciona
function LoadoutPrimaryTile.new(height: number, parent: Instance): LoadoutPrimaryTile
	local tile = TileElements.createTile(parent)
	tile.Name = "Primary"

	return setmetatable({
		_tile = tile,
		_nameLabel = createNameLabel(tile),
		_preview = createPreview(height, tile),
		_stats = createStats(tile),
		_changeButton = createChangeButton(tile),
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutPrimaryTile)
end

function LoadoutPrimaryTile.getObject(self: LoadoutPrimaryTile): Frame
	return self._tile
end

-- A altura do bloco mudou com a tela
function LoadoutPrimaryTile.resize(self: LoadoutPrimaryTile, height: number)
	self._preview:setAspectRatio(getPreviewRatio(height))
end

function LoadoutPrimaryTile.show(self: LoadoutPrimaryTile, item: LoadoutCatalog.Item)
	self._nameLabel.Text = string.upper(item.DisplayName)
	self._preview:show(item.Id)
	if item.Weapon then
		self._stats:show(item.Weapon, nil)
	end
end

function LoadoutPrimaryTile.onChangePressed(self: LoadoutPrimaryTile, callback: () -> ())
	table.insert(
		self._connections,
		self._changeButton.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutPrimaryTile.Destroy(self: LoadoutPrimaryTile)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._preview:Destroy()
	self._tile:Destroy()
end

return LoadoutPrimaryTile
