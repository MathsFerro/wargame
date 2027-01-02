--!strict
-- Painel do item visto no menu do "CHANGE": miniatura, nome, classe, atributos comparados com o
-- item equipado no slot (ou a descrição, nos itens sem atributos) e os botões. Bloqueado, o item
-- escurece sobre uma faixa do que o libera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemActions = require(script.Parent.LoadoutItemActions)
local LoadoutItemPreview = require(script.Parent.LoadoutItemPreview)
local LoadoutStatBars = require(script.Parent.LoadoutStatBars)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen.Detail

local CATEGORY_TOP = config.NameTop + config.NameHeight
local STATS_TOP = CATEGORY_TOP + config.CategoryHeight + config.StatsGap
local STATS_HEIGHT = #LoadoutConfig.Stats * config.StatRowHeight
-- O que a coluna do nome deixa livre no painel: a miniatura, os botões e os vãos
local INFO_MARGIN = config.TextLeft + config.InfoGap + config.ActionsWidth + config.Inset
local BAND_ZINDEX = 3 -- acima da miniatura

-- O que o painel mostra
export type View = {
	item: LoadoutCatalog.Item,
	equipped: LoadoutCatalog.Item?, -- o equipado no slot, com que os atributos são comparados
	isLocked: boolean,
	price: number?, -- com ele, o item bloqueado pode ser comprado
}

type State = {
	_panel: Frame,
	_preview: LoadoutItemPreview.LoadoutItemPreview,
	_band: Frame,
	_bandLabel: TextLabel,
	_nameLabel: TextLabel,
	_categoryLabel: TextLabel,
	_statsArea: Frame,
	_stats: LoadoutStatBars.LoadoutStatBars,
	_description: TextLabel,
	_actions: LoadoutItemActions.LoadoutItemActions,
}

local LoadoutItemDetail = {}
LoadoutItemDetail.__index = LoadoutItemDetail

export type LoadoutItemDetail = typeof(setmetatable({} :: State, LoadoutItemDetail))

local function createArea(name: string, position: UDim2, size: UDim2, parent: Instance): Frame
	local area = Instance.new("Frame")
	area.Name = name
	area.Position = position
	area.Size = size
	area.BackgroundTransparency = 1
	area.Parent = parent

	return area
end

local function createPreview(height: number, panel: Instance): LoadoutItemPreview.LoadoutItemPreview
	local preview = LoadoutItemPreview.new(config.PreviewWidth / height, panel)
	local holder = preview:getObject()
	holder.Position = UDim2.fromOffset(config.Inset, config.Inset)
	holder.Size = UDim2.fromOffset(config.PreviewWidth, height)

	return preview
end

-- No pé da miniatura, com o cadeado logo antes do texto, os dois juntos no centro
local function createBand(holder: Instance): (Frame, TextLabel)
	local band = SettingsElements.createFrame(ui.LockedColor, 0, holder)
	band.Name = "LockBand"
	band.AnchorPoint = Vector2.new(0, 1)
	band.Position = UDim2.fromScale(0, 1)
	band.Size = UDim2.new(1, 0, 0, config.BandHeight)
	band.ZIndex = BAND_ZINDEX
	band.Visible = false

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = band

	local lockArea = createArea("Lock", UDim2.new(), UDim2.new(0, config.BandLockWidth, 1, 0), band)
	lockArea.LayoutOrder = 1
	LoadoutElements.createLock(UDim.new(0.5, 0), config.BandLockScale, lockArea)

	local label = SettingsElements.createLabel("", config.BandTextSize, band)
	label.LayoutOrder = 2
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X

	return band, label
end

-- Uma linha de texto da coluna do nome, a top pixels do alto do painel
local function createInfoLine(top: number, height: number, panel: Instance): TextLabel
	return LoadoutElements.createText({
		textSize = config.CategoryTextSize,
		position = UDim2.fromOffset(config.TextLeft, top),
		size = UDim2.new(1, -INFO_MARGIN, 0, height),
	}, panel)
end

-- Ocupa o lugar dos atributos nos itens sem eles
local function createDescription(panel: Instance): TextLabel
	local label = createInfoLine(STATS_TOP, STATS_HEIGHT, panel)
	label.Name = "Description"
	label.TextSize = config.DescriptionTextSize
	label.TextColor3 = ui.MutedTextColor
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Top

	return label
end

-- À direita, no meio da altura do painel
local function createActions(panel: Instance): LoadoutItemActions.LoadoutItemActions
	local area = createArea(
		"Actions",
		UDim2.new(1, -config.Inset, 0.5, 0),
		UDim2.fromOffset(config.ActionsWidth, config.ActionsHeight),
		panel
	)
	area.AnchorPoint = Vector2.new(1, 0.5)

	return LoadoutItemActions.new(config.ActionsWidth, area)
end

-- height: medida de desenho. Quem cria posiciona o painel e define a largura, que vai para a coluna
-- do nome e dos atributos
function LoadoutItemDetail.new(height: number, parent: Instance): LoadoutItemDetail
	local panel = SettingsElements.createCard(ui.HeaderColor, parent)
	panel.Name = "Detail"

	local preview = createPreview(height - config.Inset * 2, panel)
	local band, bandLabel = createBand(preview:getObject())
	local nameLabel = createInfoLine(config.NameTop, config.NameHeight, panel)
	nameLabel.FontFace = menu.TitleFont
	nameLabel.TextSize = config.NameTextSize
	local categoryLabel = createInfoLine(CATEGORY_TOP, config.CategoryHeight, panel)
	categoryLabel.TextColor3 = ui.MutedTextColor
	local statsArea = createArea(
		"Stats",
		UDim2.fromOffset(config.TextLeft, STATS_TOP),
		UDim2.new(1, -INFO_MARGIN, 0, STATS_HEIGHT),
		panel
	)

	return setmetatable({
		_panel = panel,
		_preview = preview,
		_band = band,
		_bandLabel = bandLabel,
		_nameLabel = nameLabel,
		_categoryLabel = categoryLabel,
		_statsArea = statsArea,
		_stats = LoadoutStatBars.new({
			rowHeight = config.StatRowHeight,
			barHeight = config.StatBarHeight,
		}, statsArea),
		_description = createDescription(panel),
		_actions = createActions(panel),
	}, LoadoutItemDetail)
end

function LoadoutItemDetail.getObject(self: LoadoutItemDetail): Frame
	return self._panel
end

-- O nível que libera o item ou, no item de pacote, o nome do pacote
local function getBandText(item: LoadoutCatalog.Item): string
	if item.PackName then
		return string.upper(item.PackName)
	end

	return (string.gsub(config.BandLevelText, "{level}", tostring(item.RequiredLevel)))
end

local function showInfo(self: LoadoutItemDetail, view: View)
	local item = view.item
	local weapon = item.Weapon
	self._nameLabel.Text = string.upper(item.DisplayName)
	self._categoryLabel.Text = item.Category
	self._statsArea.Visible = weapon ~= nil
	self._description.Visible = weapon == nil
	self._description.Text = item.Description or ""
	if weapon then
		self._stats:show(weapon, if view.equipped then view.equipped.Weapon else nil)
	end
end

function LoadoutItemDetail.show(self: LoadoutItemDetail, view: View)
	local item = view.item
	showInfo(self, view)
	self._preview:show(item.Id)
	self._preview:setLocked(view.isLocked)
	self._band.Visible = view.isLocked
	self._bandLabel.Text = getBandText(item)
	self._actions:show({
		isEquipped = view.equipped ~= nil and view.equipped.Id == item.Id,
		isLocked = view.isLocked,
		requiredLevel = item.RequiredLevel,
		packName = item.PackName,
		price = view.price,
	})
end

function LoadoutItemDetail.setDeploying(self: LoadoutItemDetail, isDeploying: boolean)
	self._actions:setDeploying(isDeploying)
end

-- Com o menu fechado nada fica animando; o próximo show retoma
function LoadoutItemDetail.pause(self: LoadoutItemDetail)
	self._actions:pause()
end

function LoadoutItemDetail.onEquipPressed(self: LoadoutItemDetail, callback: () -> ())
	self._actions:onEquipPressed(callback)
end

function LoadoutItemDetail.onBuyPressed(self: LoadoutItemDetail, callback: () -> ())
	self._actions:onBuyPressed(callback)
end

function LoadoutItemDetail.Destroy(self: LoadoutItemDetail)
	self._actions:Destroy()
	self._preview:Destroy()
	self._panel:Destroy()
end

return LoadoutItemDetail
