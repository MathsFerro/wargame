--!strict
-- Linha do mosaico para o gadget ou o arremessável equipado: miniatura, título do slot, nome, as
-- unidades do arremessável e o "CHANGE" quadrado do slot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutChangeButton = require(script.Parent.LoadoutChangeButton)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemPreview = require(script.Parent.LoadoutItemPreview)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen
local mosaic = config.Mosaic

local PREVIEW_HEIGHT = mosaic.BottomRowHeight - mosaic.RowInset * 2
local TEXT_LEFT = mosaic.RowInset + mosaic.RowPreviewWidth + mosaic.RowTextGap
-- Reservado à direita dos textos: o "CHANGE" e a folga até ele
local TEXT_RIGHT = mosaic.RowChangeInset + mosaic.ChangeHeight + mosaic.RowTextGap

type State = {
	_tile: Frame,
	_nameLabel: TextLabel,
	_nameWidth: number,
	_countLabel: TextLabel?, -- só no arremessável
	_preview: LoadoutItemPreview.LoadoutItemPreview,
	_changeButton: TextButton,
	_connections: { RBXScriptConnection },
}

local LoadoutRowTile = {}
LoadoutRowTile.__index = LoadoutRowTile

export type LoadoutRowTile = typeof(setmetatable({} :: State, LoadoutRowTile))

local function createPreview(tile: Instance): LoadoutItemPreview.LoadoutItemPreview
	local preview = LoadoutItemPreview.new(mosaic.RowPreviewWidth / PREVIEW_HEIGHT, tile)
	local holder = preview:getObject()
	holder.Position = UDim2.fromOffset(mosaic.RowInset, mosaic.RowInset)
	holder.Size = UDim2.fromOffset(mosaic.RowPreviewWidth, PREVIEW_HEIGHT)

	return preview
end

-- Uma linha de texto entre a miniatura e o "CHANGE", a top pixels do alto do bloco. A do nome é
-- maior que as do título e das unidades
local function createLine(top: number, isName: boolean, tile: Instance): TextLabel
	local height = if isName then mosaic.RowNameHeight else mosaic.LabelHeight

	return LoadoutElements.createText({
		textSize = if isName then mosaic.RowNameTextSize else mosaic.LabelTextSize,
		position = UDim2.fromOffset(TEXT_LEFT, top),
		size = UDim2.new(1, -(TEXT_LEFT + TEXT_RIGHT), 0, height),
		isTitle = isName,
	}, tile)
end

-- Título, nome e, no arremessável, as unidades: juntos no meio da altura do bloco
local function createLines(slot: LoadoutConfig.Slot, tile: Instance): (TextLabel, TextLabel?)
	local hasCount = slot == "Throwable"
	local lineCount = if hasCount then 2 else 1
	local height = mosaic.RowNameHeight + mosaic.LabelHeight * lineCount
	local top = (mosaic.BottomRowHeight - height) / 2

	local title = createLine(top, false, tile)
	title.Text = config.SlotTitles[slot]
	title.TextColor3 = ui.MutedTextColor

	local nameTop = top + mosaic.LabelHeight
	local name = createLine(nameTop, true, tile)
	if not hasCount then
		return name, nil
	end

	local count = createLine(nameTop + mosaic.RowNameHeight, false, tile)
	count.TextColor3 = menu.AccentColor

	return name, count
end

-- Quadrado, do tamanho da área de toque
local function createChangeButton(tile: Instance): TextButton
	local button = LoadoutChangeButton.create({ isHighlighted = false, hasText = false }, tile)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -mosaic.RowChangeInset, 0.5, 0)
	button.Size = UDim2.fromOffset(mosaic.ChangeHeight, mosaic.ChangeHeight)

	return button
end

-- width: largura de desenho do bloco. Quem cria o posiciona
function LoadoutRowTile.new(
	slot: LoadoutConfig.Slot,
	width: number,
	parent: Instance
): LoadoutRowTile
	local tile = TileElements.createTile(parent)
	tile.Name = slot
	local nameLabel, countLabel = createLines(slot, tile)

	return setmetatable({
		_tile = tile,
		_nameLabel = nameLabel,
		_nameWidth = width - TEXT_LEFT - TEXT_RIGHT,
		_countLabel = countLabel,
		_preview = createPreview(tile),
		_changeButton = createChangeButton(tile),
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutRowTile)
end

function LoadoutRowTile.getObject(self: LoadoutRowTile): Frame
	return self._tile
end

function LoadoutRowTile.show(self: LoadoutRowTile, item: LoadoutCatalog.Item)
	local name = string.upper(item.DisplayName)
	self._nameLabel.Text = name
	self._nameLabel.TextSize =
		SettingsElements.getFittingTextSize(name, mosaic.RowNameTextSize, self._nameWidth)
	self._preview:show(item.Id)

	local throwable = ThrowableConfig.Throwables[item.Id]
	if self._countLabel and throwable then
		self._countLabel.Text = (
			string.gsub(mosaic.CountText, "{count}", tostring(throwable.Count))
		)
	end
end

function LoadoutRowTile.onChangePressed(self: LoadoutRowTile, callback: () -> ())
	table.insert(
		self._connections,
		self._changeButton.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutRowTile.Destroy(self: LoadoutRowTile)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._preview:Destroy()
	self._tile:Destroy()
end

return LoadoutRowTile
