--!strict
-- Cartão de um item: miniatura, nome, marca de equipada, destaque do cartão visto e o estado
-- bloqueado, escurecido e com uma faixa do que o libera: o nível ou o pacote.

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

local ICON_SIZE = 86
local NAME_HEIGHT = 24
local NAME_SIZE = 14 -- nomes longos diminuem para caber
local NAME_MIN_WIDTH = 77 -- do nome, na menor tela
local TEXT_INSET = 8
local MARK_TEXT = "EQUIPPED"
local MARK_SIZE = Vector2.new(74, 19)
local MARK_TEXT_SIZE = 13
local BAND_HEIGHT = 32
local BAND_GAP = 4 -- até o nome, para a faixa não cobrir o item
local BAND_TEXT_SIZE = 13
local LOCK_BODY_SIZE = Vector2.new(14, 11)
local LOCK_SHACKLE_SIZE = 9
local LOCK_SHACKLE_THICKNESS = 2
local LOCK_CENTER_X = 13 -- da borda esquerda da faixa ao meio do cadeado
local LEVEL_TEXT = "LEVEL {level}"

type State = {
	_button: TextButton,
	_stroke: UIStroke,
	_mark: TextLabel,
	_icon: ItemIcon.ItemIcon,
	_lockText: string,
	_lockParts: { GuiObject }?, -- criadas no primeiro bloqueio
	_connections: { RBXScriptConnection },
}

local LoadoutCard = {}
LoadoutCard.__index = LoadoutCard

export type LoadoutCard = typeof(setmetatable({} :: State, LoadoutCard))

local function createIconHolder(parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.new(0.5, 0, 0.5, -NAME_HEIGHT / 3)
	holder.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	return holder
end

local function createName(text: string, parent: Instance)
	local textSize = SettingsElements.getFittingTextSize(text, NAME_SIZE, NAME_MIN_WIDTH)
	local label = SettingsElements.createLabel(text, textSize, parent)
	label.Position = UDim2.new(0, TEXT_INSET, 1, -NAME_HEIGHT)
	label.Size = UDim2.new(1, -TEXT_INSET * 2, 0, NAME_HEIGHT)
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = 2
end

local function createEquippedMark(parent: Instance): TextLabel
	local mark = SettingsElements.createLabel(MARK_TEXT, MARK_TEXT_SIZE, parent)
	mark.Position = UDim2.fromOffset(TEXT_INSET / 2, TEXT_INSET / 2)
	mark.Size = UDim2.fromOffset(MARK_SIZE.X, MARK_SIZE.Y)
	mark.BackgroundColor3 = config.EquippedMarkColor
	mark.BackgroundTransparency = 0
	mark.TextXAlignment = Enum.TextXAlignment.Center
	mark.Visible = false
	mark.ZIndex = 2
	SettingsElements.addCorner(mark)

	return mark
end

-- Cadeado desenhado por código, para não depender de imagem
local function createLock(band: Frame)
	local body = SettingsElements.createFrame(menu.TextColor, 0, band)
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.new(0, LOCK_CENTER_X, 0.5, -1)
	body.Size = UDim2.fromOffset(LOCK_BODY_SIZE.X, LOCK_BODY_SIZE.Y)
	body.ZIndex = 2
	SettingsElements.addCorner(body)

	-- Só o contorno redondo aparece; a metade de baixo fica atrás do corpo
	local shackle = SettingsElements.createFrame(menu.TextColor, 1, band)
	shackle.AnchorPoint = Vector2.one / 2
	shackle.Position = body.Position
	shackle.Size = UDim2.fromOffset(LOCK_SHACKLE_SIZE, LOCK_SHACKLE_SIZE)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = shackle
	local stroke = Instance.new("UIStroke")
	stroke.Color = menu.TextColor
	stroke.Thickness = LOCK_SHACKLE_THICKNESS
	stroke.Parent = shackle
end

-- Escurece a miniatura, sem cobrir o nome
local function createShade(parent: Instance): Frame
	local shade = SettingsElements.createFrame(
		config.LockedShadeColor,
		config.LockedShadeTransparency,
		parent
	)
	shade.Name = "Shade"
	shade.Size = UDim2.new(1, 0, 1, -NAME_HEIGHT)
	shade.ZIndex = 3
	SettingsElements.addCorner(shade)

	return shade
end

-- O nome do pacote vai com uma palavra por linha, para caber na menor tela
local function getLockText(item: LoadoutCatalog.Item): string
	if item.PackName then
		return (string.gsub(string.upper(item.PackName), " ", "\n"))
	end

	return (string.gsub(LEVEL_TEXT, "{level}", tostring(item.RequiredLevel)))
end

-- Atravessa o cartão, acima do nome, com o cadeado e o que libera o item
local function createLockBand(text: string, parent: Instance): Frame
	local band = SettingsElements.createFrame(config.LockedColor, 0, parent)
	band.Name = "LockBand"
	band.AnchorPoint = Vector2.new(0, 1)
	band.Position = UDim2.new(0, 0, 1, -(NAME_HEIGHT + BAND_GAP))
	band.Size = UDim2.new(1, 0, 0, BAND_HEIGHT)
	band.ZIndex = 4
	SettingsElements.addBorder(ui.BorderColor, band)
	createLock(band)

	local label = SettingsElements.createLabel(text, BAND_TEXT_SIZE, band)
	label.FontFace = menu.TitleFont
	label.Position = UDim2.fromOffset(LOCK_CENTER_X * 2, 0)
	label.Size = UDim2.new(1, -LOCK_CENTER_X * 2, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = 0.5

	return band
end

function LoadoutCard.new(item: LoadoutCatalog.Item, parent: Instance): LoadoutCard
	local button = LoadoutElements.createCardButton(item.Id, parent)
	button.LayoutOrder = item.SortOrder
	local stroke = SettingsElements.addBorder(ui.BorderColor, button)
	createName(string.upper(item.DisplayName), button)
	local viewModelItem = ViewModelConfig.Items[item.Id]

	return setmetatable({
		_button = button,
		_stroke = stroke,
		_mark = createEquippedMark(button),
		_icon = ItemIcon.new(item.Id, viewModelItem, createIconHolder(button)),
		_lockText = getLockText(item),
		_lockParts = nil :: { GuiObject }?,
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
	self._stroke.Color = if isViewed then menu.AccentColor else ui.BorderColor
	self._stroke.Thickness = if isViewed then config.ViewedBorderThickness else menu.BorderThickness
	self._button.BackgroundColor3 = if isViewed then ui.SelectedCardColor else ui.CardColor
end

function LoadoutCard.setEquipped(self: LoadoutCard, isEquipped: boolean)
	self._mark.Visible = isEquipped
end

-- Miniatura escurecida e faixa do que libera o item
function LoadoutCard.setLocked(self: LoadoutCard, isLocked: boolean)
	local parts = self._lockParts
	if not parts then
		if not isLocked then
			return
		end
		self._lockParts = {
			createShade(self._button),
			createLockBand(self._lockText, self._button),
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
