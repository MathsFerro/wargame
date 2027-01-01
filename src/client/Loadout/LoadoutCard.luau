--!strict
-- Cartão de um item, em linha na lista: miniatura, nome, marca de equipado, destaque do cartão
-- visto e o estado bloqueado, com a miniatura escurecida e a etiqueta do que o libera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local BAR_WIDTH = 5
local ICON_LEFT = 8
local SIDE_INSET = 6 -- da etiqueta e da marca até a borda direita
local NAME_GAP = 8 -- entre a miniatura e o nome
local NAME_LEFT = ICON_LEFT + config.RowIconSize.X + NAME_GAP
local NAME_RIGHT = config.LockTagSize.X + SIDE_INSET + 4 -- reservado à direita do nome
local NAME_SIZE = 13 -- nomes longos diminuem para caber
local NAME_MIN_WIDTH = 70 -- do nome, na menor tela
local MARK_TEXT = "\u{2714}"
local MARK_SIZE = 22
local MARK_TEXT_SIZE = 14
local TAG_TEXT_SIZE = 11
local TAG_LOCK_CENTER_X = 12
local TAG_TEXT_LEFT = 21
local LEVEL_TEXT = "LV {level}"
local PACK_TEXT = "PACK"

type State = {
	_button: TextButton,
	_stroke: UIStroke,
	_bar: Frame,
	_mark: TextLabel,
	_iconHolder: Frame,
	_icon: ItemIcon.ItemIcon,
	_lockText: string,
	_lockParts: { GuiObject }?, -- criadas no primeiro bloqueio
	_isEquipped: boolean,
	_isLocked: boolean,
	_connections: { RBXScriptConnection },
}

local LoadoutCard = {}
LoadoutCard.__index = LoadoutCard

export type LoadoutCard = typeof(setmetatable({} :: State, LoadoutCard))

-- Fundo claro atrás da miniatura, para os itens escuros aparecerem
local function createIconHolder(parent: Instance): Frame
	local holder = SettingsElements.createFrame(ui.PreviewColor, 0, parent)
	holder.Name = "Preview"
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0, ICON_LEFT, 0.5, 0)
	holder.Size = UDim2.fromOffset(config.RowIconSize.X, config.RowIconSize.Y)
	SettingsElements.addCorner(holder)

	return holder
end

local function createBar(parent: Instance): Frame
	local bar = SettingsElements.createFrame(menu.AccentColor, 0, parent)
	bar.Size = UDim2.new(0, BAR_WIDTH, 1, 0)
	bar.Visible = false

	return bar
end

local function createName(text: string, parent: Instance)
	local textSize = SettingsElements.getFittingTextSize(text, NAME_SIZE, NAME_MIN_WIDTH)
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.Position = UDim2.fromOffset(NAME_LEFT, 0)
	label.Size = UDim2.new(1, -(NAME_LEFT + NAME_RIGHT), 1, 0)
	label.TextTruncate = Enum.TextTruncate.AtEnd
end

-- Preso à direita, no meio da altura do cartão
local function placeAtRight(object: GuiObject, size: Vector2)
	object.AnchorPoint = Vector2.new(1, 0.5)
	object.Position = UDim2.new(1, -SIDE_INSET, 0.5, 0)
	object.Size = UDim2.fromOffset(size.X, size.Y)
end

local function createEquippedMark(parent: Instance): TextLabel
	local mark = SettingsElements.createLabel(MARK_TEXT, MARK_TEXT_SIZE, parent)
	placeAtRight(mark, Vector2.one * MARK_SIZE)
	mark.BackgroundColor3 = config.EquippedMarkColor
	mark.BackgroundTransparency = 0
	mark.TextXAlignment = Enum.TextXAlignment.Center
	mark.Visible = false
	SettingsElements.addCorner(mark)

	return mark
end

local function createShade(iconHolder: Instance): Frame
	local shade = SettingsElements.createFrame(
		config.LockedShadeColor,
		config.LockedShadeTransparency,
		iconHolder
	)
	shade.Name = "Shade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.ZIndex = 3
	SettingsElements.addCorner(shade)

	return shade
end

-- Na lista cabe só o resumo do que libera o item; o painel diz por extenso
local function getLockText(item: LoadoutCatalog.Item): string
	if item.PackName then
		return PACK_TEXT
	end

	return (string.gsub(LEVEL_TEXT, "{level}", tostring(item.RequiredLevel)))
end

local function createLockTag(text: string, parent: Instance): Frame
	local tag = SettingsElements.createFrame(config.LockedColor, 0, parent)
	tag.Name = "LockTag"
	placeAtRight(tag, config.LockTagSize)
	SettingsElements.addCorner(tag)
	LoadoutElements.createLock(UDim.new(0, TAG_LOCK_CENTER_X), tag)

	local label = SettingsElements.createLabel(text, TAG_TEXT_SIZE, tag)
	label.FontFace = menu.TitleFont
	label.Position = UDim2.fromOffset(TAG_TEXT_LEFT, 0)
	label.Size = UDim2.new(1, -TAG_TEXT_LEFT, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return tag
end

function LoadoutCard.new(item: LoadoutCatalog.Item, parent: Instance): LoadoutCard
	local button = LoadoutElements.createCardButton(item.Id, parent)
	button.LayoutOrder = item.SortOrder
	button.Size = UDim2.new(1, 0, 0, config.RowHeight)
	local stroke = SettingsElements.addBorder(ui.BorderColor, button)
	createName(string.upper(item.DisplayName), button)
	local iconHolder = createIconHolder(button)
	local icon = ItemIcon.new(item.Id, ViewModelConfig.Items[item.Id], iconHolder, {
		AspectRatio = config.RowIconSize.X / config.RowIconSize.Y,
	})

	return setmetatable({
		_button = button,
		_stroke = stroke,
		_bar = createBar(button),
		_mark = createEquippedMark(button),
		_iconHolder = iconHolder,
		_icon = icon,
		_lockText = getLockText(item),
		_lockParts = nil :: { GuiObject }?,
		_isEquipped = false,
		_isLocked = false,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutCard)
end

function LoadoutCard.onPressed(self: LoadoutCard, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutCard.getObject(self: LoadoutCard): GuiObject
	return self._button
end

function LoadoutCard.setVisible(self: LoadoutCard, isVisible: boolean)
	self._button.Visible = isVisible
end

function LoadoutCard.setViewed(self: LoadoutCard, isViewed: boolean)
	self._bar.Visible = isViewed
	self._stroke.Color = if isViewed then menu.AccentColor else ui.BorderColor
	self._stroke.Thickness = if isViewed then config.ViewedBorderThickness else menu.BorderThickness
	self._button.BackgroundColor3 = if isViewed then ui.SelectedCardColor else ui.CardColor
end

-- A etiqueta de bloqueio ocupa o lugar da marca
local function refreshMark(self: LoadoutCard)
	self._mark.Visible = self._isEquipped and not self._isLocked
end

function LoadoutCard.setEquipped(self: LoadoutCard, isEquipped: boolean)
	self._isEquipped = isEquipped
	refreshMark(self)
end

-- Miniatura escurecida e etiqueta do que libera o item
function LoadoutCard.setLocked(self: LoadoutCard, isLocked: boolean)
	self._isLocked = isLocked
	refreshMark(self)

	local parts = self._lockParts
	if not parts then
		if not isLocked then
			return
		end
		self._lockParts = {
			createShade(self._iconHolder),
			createLockTag(self._lockText, self._button),
		}
		return
	end

	for _, part in parts do
		part.Visible = isLocked
	end
end

function LoadoutCard.Destroy(self: LoadoutCard)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._icon:Destroy()
	self._button:Destroy()
end

return LoadoutCard
