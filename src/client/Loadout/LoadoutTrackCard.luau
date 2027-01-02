--!strict
-- Cartão de um item na trilha de níveis: miniatura, nome, marca de equipado, destaque do cartão
-- visto e o estado bloqueado, com a miniatura escurecida e a etiqueta do que o libera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemPreview = require(script.Parent.LoadoutItemPreview)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local screenConfig = LoadoutConfig.Screen
local config = screenConfig.Track

local OVERLAY_ZINDEX = 3 -- acima da miniatura

-- Igual para todos os cartões de uma trilha
export type CardLayout = {
	size: Vector2, -- medida de desenho do cartão
	nameHeight: number,
	isNameWrapped: boolean, -- o nome pode quebrar em duas linhas
}

type State = {
	_button: TextButton,
	_stroke: UIStroke,
	_preview: LoadoutItemPreview.LoadoutItemPreview,
	_mark: TextLabel,
	_lockTag: Frame,
	_connections: { RBXScriptConnection },
}

local LoadoutTrackCard = {}
LoadoutTrackCard.__index = LoadoutTrackCard

export type LoadoutTrackCard = typeof(setmetatable({} :: State, LoadoutTrackCard))

local function createPreview(
	layout: CardLayout,
	button: Instance
): LoadoutItemPreview.LoadoutItemPreview
	local inset = config.CardInset
	local size = Vector2.new(layout.size.X - inset * 2, layout.size.Y - inset - layout.nameHeight)
	local preview = LoadoutItemPreview.new(size.X / size.Y, button)
	local holder = preview:getObject()
	holder.Position = UDim2.fromOffset(inset, inset)
	holder.Size = UDim2.fromOffset(size.X, size.Y)

	return preview
end

-- No pé do cartão. Em uma linha, o nome longo diminui para caber
local function createName(text: string, layout: CardLayout, button: Instance)
	local inset = config.CardInset
	local label = LoadoutElements.createText({
		text = text,
		textSize = config.CardNameTextSize,
		position = UDim2.new(0, inset, 1, -layout.nameHeight),
		size = UDim2.new(1, -inset * 2, 0, layout.nameHeight),
	}, button)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextWrapped = layout.isNameWrapped
	if layout.isNameWrapped then
		return
	end

	local width = layout.size.X - inset * 2
	local fitting = SettingsElements.getFittingTextSize(text, config.CardNameTextSize, width)
	label.TextSize = math.max(fitting, config.CardMinNameTextSize)
end

-- No canto de cima, à direita da miniatura
local function createEquippedMark(holder: Instance): TextLabel
	local mark = SettingsElements.createLabel(config.MarkText, config.MarkTextSize, holder)
	mark.Name = "Equipped"
	mark.AnchorPoint = Vector2.new(1, 0)
	mark.Position = UDim2.fromScale(1, 0)
	mark.Size = UDim2.fromOffset(config.MarkSize, config.MarkSize)
	mark.BackgroundColor3 = screenConfig.EquippedMarkColor
	mark.BackgroundTransparency = 0
	mark.TextXAlignment = Enum.TextXAlignment.Center
	mark.ZIndex = OVERLAY_ZINDEX
	mark.Visible = false
	SettingsElements.addCorner(mark)

	return mark
end

-- Na trilha cabe só o resumo do que libera o item; o painel diz por extenso
local function getLockText(item: LoadoutCatalog.Item): string
	if item.PackName then
		return config.NodePackText
	end

	return (string.gsub(config.NodeLevelText, "{level}", tostring(item.RequiredLevel)))
end

-- No canto de cima, à esquerda da miniatura: o cadeado e o nível, ou o pacote
local function createLockTag(text: string, holder: Instance): Frame
	local tag = SettingsElements.createFrame(ui.LockedColor, 0, holder)
	tag.Name = "LockTag"
	tag.Size = UDim2.fromOffset(config.LockTagSize.X, config.LockTagSize.Y)
	tag.ZIndex = OVERLAY_ZINDEX
	tag.Visible = false
	SettingsElements.addCorner(tag)

	local lockWidth = config.LockTagLockWidth
	LoadoutElements.createLock(UDim.new(0, lockWidth / 2), config.LockScale, tag)
	local label = LoadoutElements.createText({
		text = text,
		textSize = config.LockTagTextSize,
		position = UDim2.fromOffset(lockWidth, 0),
		size = UDim2.new(1, -lockWidth, 1, 0),
		isTitle = true,
	}, tag)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return tag
end

-- Quem cria posiciona o cartão
function LoadoutTrackCard.new(
	item: LoadoutCatalog.Item,
	layout: CardLayout,
	parent: Instance
): LoadoutTrackCard
	local button = LoadoutElements.createCardButton(item.Id, parent)
	button.Size = UDim2.fromOffset(layout.size.X, layout.size.Y)
	button.Selectable = false
	createName(string.upper(item.DisplayName), layout, button)
	local preview = createPreview(layout, button)
	preview:show(item.Id)
	local holder = preview:getObject()

	return setmetatable({
		_button = button,
		_stroke = SettingsElements.addBorder(ui.BorderColor, button),
		_preview = preview,
		_mark = createEquippedMark(holder),
		_lockTag = createLockTag(getLockText(item), holder),
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutTrackCard)
end

function LoadoutTrackCard.getObject(self: LoadoutTrackCard): TextButton
	return self._button
end

function LoadoutTrackCard.onPressed(self: LoadoutTrackCard, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

local function getBackgroundColor(isViewed: boolean, isLocked: boolean): Color3
	if isViewed then
		return ui.SelectedCardColor
	end

	return if isLocked then screenConfig.LockedCardColor else ui.CardColor
end

-- A etiqueta de bloqueio e a marca de equipado não aparecem juntas
function LoadoutTrackCard.show(
	self: LoadoutTrackCard,
	isViewed: boolean,
	isEquipped: boolean,
	isLocked: boolean
)
	self._button.BackgroundColor3 = getBackgroundColor(isViewed, isLocked)
	self._stroke.Color = if isViewed then menu.AccentColor else ui.BorderColor
	self._stroke.Thickness = if isViewed
		then screenConfig.ViewedBorderThickness
		else menu.BorderThickness
	self._preview:setLocked(isLocked)
	self._lockTag.Visible = isLocked
	self._mark.Visible = isEquipped and not isLocked
end

function LoadoutTrackCard.Destroy(self: LoadoutTrackCard)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._preview:Destroy()
	self._button:Destroy()
end

return LoadoutTrackCard
