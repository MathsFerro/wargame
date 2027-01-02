--!strict
-- Bloco dourado do mosaico com o próximo desbloqueio: miniatura, nome, nível que o libera e a barra
-- da XP até esse nível. Só informa: não é tocável. Sem item para mostrar, some.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemPreview = require(script.Parent.LoadoutItemPreview)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local mosaic = LoadoutConfig.Screen.Mosaic

local PREVIEW_HEIGHT = mosaic.BottomRowHeight - mosaic.RowInset * 2
local TEXT_LEFT = mosaic.RowInset + mosaic.RowPreviewWidth + mosaic.RowTextGap
local TEXT_WIDTH = UDim.new(1, -(TEXT_LEFT + mosaic.RowTextGap))
local BAR_GAP = 1 -- entre o nível e a barra
-- As três linhas de texto ficam logo acima da barra, que fica no pé do bloco
local TEXT_HEIGHT = mosaic.LabelHeight * 2 + mosaic.NextUnlockNameHeight
local TEXT_TOP = mosaic.BottomRowHeight
	- mosaic.RowInset
	- mosaic.NextUnlockBarHeight
	- BAR_GAP
	- TEXT_HEIGHT

type State = {
	_tile: Frame,
	_nameLabel: TextLabel,
	_levelLabel: TextLabel,
	_fill: Frame,
	_preview: LoadoutItemPreview.LoadoutItemPreview,
}

local LoadoutNextUnlockTile = {}
LoadoutNextUnlockTile.__index = LoadoutNextUnlockTile

export type LoadoutNextUnlockTile = typeof(setmetatable({} :: State, LoadoutNextUnlockTile))

local function createPreview(tile: Instance): LoadoutItemPreview.LoadoutItemPreview
	local preview = LoadoutItemPreview.new(mosaic.RowPreviewWidth / PREVIEW_HEIGHT, tile)
	local holder = preview:getObject()
	holder.Position = UDim2.fromOffset(mosaic.RowInset, mosaic.RowInset)
	holder.Size = UDim2.fromOffset(mosaic.RowPreviewWidth, PREVIEW_HEIGHT)

	return preview
end

-- Uma linha de texto ao lado da miniatura. A do nome é maior que as do título e do nível
local function createLine(top: number, isName: boolean, tile: Instance): TextLabel
	local height = if isName then mosaic.NextUnlockNameHeight else mosaic.LabelHeight

	return LoadoutElements.createText({
		textSize = if isName then mosaic.NextUnlockNameTextSize else mosaic.LabelTextSize,
		position = UDim2.fromOffset(TEXT_LEFT, top),
		size = UDim2.new(TEXT_WIDTH.Scale, TEXT_WIDTH.Offset, 0, height),
		isTitle = isName,
	}, tile)
end

local function createBarFill(tile: Instance): Frame
	local track = SettingsElements.createFrame(ui.TrackColor, 0, tile)
	track.Name = "Bar"
	track.AnchorPoint = Vector2.new(0, 1)
	track.Position = UDim2.new(0, TEXT_LEFT, 1, -mosaic.RowInset)
	track.Size = UDim2.new(TEXT_WIDTH.Scale, TEXT_WIDTH.Offset, 0, mosaic.NextUnlockBarHeight)

	local fill = SettingsElements.createFrame(ui.GoldColor, 0, track)
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)

	return fill
end

-- Nasce escondido. Quem cria o posiciona
function LoadoutNextUnlockTile.new(parent: Instance): LoadoutNextUnlockTile
	local tile = TileElements.createGoldTile(parent)
	tile.Name = "NextUnlock"
	tile.Visible = false

	local title = createLine(TEXT_TOP, false, tile)
	title.Text = mosaic.NextUnlockTitle
	title.TextColor3 = ui.GoldColor
	local nameTop = TEXT_TOP + mosaic.LabelHeight
	local levelLabel = createLine(nameTop + mosaic.NextUnlockNameHeight, false, tile)
	levelLabel.TextColor3 = ui.MutedTextColor

	return setmetatable({
		_tile = tile,
		_nameLabel = createLine(nameTop, true, tile),
		_levelLabel = levelLabel,
		_fill = createBarFill(tile),
		_preview = createPreview(tile),
	}, LoadoutNextUnlockTile)
end

function LoadoutNextUnlockTile.getObject(self: LoadoutNextUnlockTile): Frame
	return self._tile
end

-- progress: de 0 a 1, quanto da XP até o nível do item já foi feita. Sem item, o bloco some
function LoadoutNextUnlockTile.show(
	self: LoadoutNextUnlockTile,
	item: LoadoutCatalog.Item?,
	progress: number
)
	self._tile.Visible = item ~= nil
	if not item then
		return
	end

	local level = tostring(item.RequiredLevel)
	self._nameLabel.Text = string.upper(item.DisplayName)
	self._levelLabel.Text = (string.gsub(mosaic.NextUnlockLevelText, "{level}", level))
	self._fill.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
	self._preview:show(item.Id)
end

function LoadoutNextUnlockTile.Destroy(self: LoadoutNextUnlockTile)
	self._preview:Destroy()
	self._tile:Destroy()
end

return LoadoutNextUnlockTile
