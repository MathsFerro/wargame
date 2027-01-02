--!strict
-- Bloco da arma secundária equipada no mosaico: nome, miniatura e o "CHANGE" do slot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutChangeButton = require(script.Parent.LoadoutChangeButton)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemPreview = require(script.Parent.LoadoutItemPreview)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen
local mosaic = config.Mosaic

local NAME_TOP = mosaic.LabelTop + mosaic.LabelHeight
local PREVIEW_TOP = NAME_TOP + mosaic.SecondaryNameHeight + mosaic.PreviewGap
-- Do pé do bloco até o pé da miniatura: o "CHANGE" e os vãos
local PREVIEW_BOTTOM = mosaic.Inset + mosaic.ChangeHeight + mosaic.PreviewGap

type State = {
	_tile: Frame,
	_nameLabel: TextLabel,
	_preview: LoadoutItemPreview.LoadoutItemPreview,
	_changeButton: TextButton,
	_connections: { RBXScriptConnection },
}

local LoadoutSecondaryTile = {}
LoadoutSecondaryTile.__index = LoadoutSecondaryTile

export type LoadoutSecondaryTile = typeof(setmetatable({} :: State, LoadoutSecondaryTile))

local function createNameLabel(tile: Instance): TextLabel
	local inset = mosaic.Inset
	LoadoutElements.createText({
		text = config.SlotTitles.Secondary,
		textSize = mosaic.LabelTextSize,
		position = UDim2.fromOffset(inset, mosaic.LabelTop),
		size = UDim2.new(1, -inset * 2, 0, mosaic.LabelHeight),
		color = ui.MutedTextColor,
	}, tile)

	return LoadoutElements.createText({
		textSize = mosaic.SecondaryNameTextSize,
		position = UDim2.fromOffset(inset, NAME_TOP),
		size = UDim2.new(1, -inset * 2, 0, mosaic.SecondaryNameHeight),
		isTitle = true,
	}, tile)
end

local function createPreview(size: Vector2, tile: Instance): LoadoutItemPreview.LoadoutItemPreview
	local preview = LoadoutItemPreview.new(size.X / size.Y, tile)
	local holder = preview:getObject()
	holder.Position = UDim2.fromOffset(mosaic.Inset, PREVIEW_TOP)
	holder.Size = UDim2.fromOffset(size.X, size.Y)

	return preview
end

local function createChangeButton(tile: Instance): TextButton
	local button = LoadoutChangeButton.create({ isHighlighted = false, hasText = true }, tile)
	button.AnchorPoint = Vector2.new(0, 1)
	button.Position = UDim2.new(0, mosaic.Inset, 1, -mosaic.Inset)
	button.Size = UDim2.new(1, -mosaic.Inset * 2, 0, mosaic.ChangeHeight)

	return button
end

-- size: medida de desenho do bloco. Quem cria o posiciona
function LoadoutSecondaryTile.new(size: Vector2, parent: Instance): LoadoutSecondaryTile
	local tile = TileElements.createTile(parent)
	tile.Name = "Secondary"
	local previewSize =
		Vector2.new(size.X - mosaic.Inset * 2, size.Y - PREVIEW_TOP - PREVIEW_BOTTOM)

	return setmetatable({
		_tile = tile,
		_nameLabel = createNameLabel(tile),
		_preview = createPreview(previewSize, tile),
		_changeButton = createChangeButton(tile),
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutSecondaryTile)
end

function LoadoutSecondaryTile.getObject(self: LoadoutSecondaryTile): Frame
	return self._tile
end

function LoadoutSecondaryTile.show(self: LoadoutSecondaryTile, item: LoadoutCatalog.Item)
	self._nameLabel.Text = string.upper(item.DisplayName)
	self._preview:show(item.Id)
end

function LoadoutSecondaryTile.onChangePressed(self: LoadoutSecondaryTile, callback: () -> ())
	table.insert(
		self._connections,
		self._changeButton.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutSecondaryTile.Destroy(self: LoadoutSecondaryTile)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._preview:Destroy()
	self._tile:Destroy()
end

return LoadoutSecondaryTile
