--!strict
-- Menu do "CHANGE" de um slot: o título, o "X" que volta ao mosaico, a trilha de níveis e, no pé, o
-- painel do item visto. Enche a tela, inclusive a faixa do topo, e a trilha cresce com ela. Só
-- mostra: quem guarda a escolha é a tela.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutItemDetail = require(script.Parent.LoadoutItemDetail)
local LoadoutTrack = require(script.Parent.LoadoutTrack)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local screenConfig = LoadoutConfig.Screen
local config = screenConfig.ChangeMenu

local SUBTITLE_TOP = config.TitleTop + config.TitleHeight

-- O que o menu mostra
export type View = {
	slot: LoadoutConfig.Slot,
	viewedId: string,
	equippedId: string,
	level: number, -- decide os nós e os bloqueios da tela
	shownLevel: number?, -- nil sem os dados carregados: o subtítulo some
	isLocked: (itemId: string) -> boolean,
	price: number?, -- do item visto, quando ele pode ser comprado
}

type State = {
	_host: Frame,
	_trackArea: Frame,
	_trackSize: Vector2,
	_view: View?, -- a última mostrada
	_titleLabel: TextLabel,
	_subtitleLabel: TextLabel,
	_swipeLabel: TextLabel,
	_closeButton: TextButton,
	_detail: LoadoutItemDetail.LoadoutItemDetail,
	_tracks: { [string]: LoadoutTrack.LoadoutTrack }, -- pelo slot, criadas na primeira abertura
	_track: LoadoutTrack.LoadoutTrack?, -- a do slot aberto
	_isTouch: boolean,
	_itemPressed: ((itemId: string) -> ())?,
	_connections: { RBXScriptConnection },
}

local LoadoutChangeMenu = {}
LoadoutChangeMenu.__index = LoadoutChangeMenu

export type LoadoutChangeMenu = typeof(setmetatable({} :: State, LoadoutChangeMenu))

local function createPanel(host: Instance): Frame
	local panel = SettingsElements.createFrame(ui.BodyColor, 0, host)
	panel.Name = "Panel"
	panel.Size = UDim2.fromScale(1, 1)
	SettingsElements.addCorner(panel)
	local stroke = SettingsElements.addBorder(menu.AccentColor, panel)
	stroke.Thickness = config.BorderThickness

	return panel
end

-- Uma linha do cabeçalho, que placeHeader posiciona na horizontal
local function createHeaderLine(top: number, height: number, panel: Instance): TextLabel
	return LoadoutElements.createText({
		textSize = config.SubtitleTextSize,
		position = UDim2.fromOffset(config.Padding, top),
		size = UDim2.fromOffset(0, height),
	}, panel)
end

local function createCloseButton(panel: Instance): TextButton
	local button = TileElements.createCloseButton(panel)
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -config.CloseInset, 0, config.CloseInset)

	return button
end

-- Dica de arrasto, à esquerda do "X": só no toque e quando a trilha rola
local function createSwipeLabel(panel: Instance): TextLabel
	local right = config.CloseInset + ui.Tile.CloseSize + config.SwipeGap
	local label = LoadoutElements.createText({
		text = config.SwipeText,
		textSize = config.SubtitleTextSize,
		position = UDim2.new(1, -right, 0, config.CloseInset),
		size = UDim2.fromOffset(config.SwipeWidth, ui.Tile.CloseSize),
		isTitle = true,
		color = menu.AccentColor,
	}, panel)
	label.Name = "Swipe"
	label.AnchorPoint = Vector2.new(1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Visible = false

	return label
end

-- O que sobra entre o cabeçalho e o painel do item, em medida de desenho
local function getTrackSize(host: Frame): Vector2
	local size = host.Size
	local detailSpace = config.DetailHeight + config.DetailGap + config.Padding

	return Vector2.new(
		size.X.Offset - config.Padding * 2,
		size.Y.Offset - config.TrackTop - detailSpace
	)
end

local function createTrackArea(panel: Instance): Frame
	local area = Instance.new("Frame")
	area.Name = "Tracks"
	area.Position = UDim2.fromOffset(config.Padding, config.TrackTop)
	area.BackgroundTransparency = 1
	area.Parent = panel

	return area
end

local function createDetail(panel: Instance): LoadoutItemDetail.LoadoutItemDetail
	local detail = LoadoutItemDetail.new(config.DetailHeight, panel)
	local object = detail:getObject()
	object.Size = UDim2.new(1, -config.Padding * 2, 0, config.DetailHeight)
	object.AnchorPoint = Vector2.new(0, 1)
	object.Position = UDim2.new(0, config.Padding, 1, -config.Padding)

	return detail
end

local function refreshSwipe(self: LoadoutChangeMenu)
	local track = self._track
	self._swipeLabel.Visible = self._isTouch and track ~= nil and track:canScroll()
end

-- O título fica na faixa do topo, depois dos botões do Roblox, que têm medida em pixels da tela
local function placeHeader(self: LoadoutChangeMenu)
	local host = self._host
	local width = host.Size.X.Offset
	local pixelScale = host.AbsoluteSize.X / width
	if pixelScale <= 0 then
		return
	end

	local robloxRight = (GuiService.TopbarInset.Min.X - host.AbsolutePosition.X) / pixelScale
	local left = math.max(0, robloxRight) + config.Padding
	local right = config.CloseInset + ui.Tile.CloseSize + config.SwipeGap
	for _, label in { self._titleLabel, self._subtitleLabel } do
		label.Position = UDim2.fromOffset(left, label.Position.Y.Offset)
		label.Size = UDim2.fromOffset(width - left - right, label.Size.Y.Offset)
	end
end

-- A roda do mouse rola a trilha para os lados: para baixo anda para o fim dela
local function onInputChanged(self: LoadoutChangeMenu, input: InputObject)
	local track = self._track
	if not track or not self._host.Visible then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseWheel then
		return
	end

	track:scrollSteps(-math.sign(input.Position.Z))
end

local function destroyTracks(self: LoadoutChangeMenu)
	for _, track in self._tracks do
		track:Destroy()
	end
	table.clear(self._tracks)
	self._track = nil
end

-- As trilhas são montadas para uma medida: se ela muda (janela redimensionada), são refeitas
local function onHostResized(self: LoadoutChangeMenu)
	placeHeader(self)
	local trackSize = getTrackSize(self._host)
	if trackSize == self._trackSize then
		return
	end

	self._trackSize = trackSize
	self._trackArea.Size = UDim2.fromOffset(trackSize.X, trackSize.Y)
	destroyTracks(self)
	if self._host.Visible and self._view then
		self:open(self._view)
	end
end

-- host: a área do menu, que engole os toques e nasce escondida. O Size dela, em Offset, é a medida
-- de desenho, e o menu acompanha as mudanças
function LoadoutChangeMenu.new(host: Frame): LoadoutChangeMenu
	local panel = createPanel(host)
	local titleLabel = createHeaderLine(config.TitleTop, config.TitleHeight, panel)
	titleLabel.FontFace = menu.TitleFont
	titleLabel.TextSize = config.TitleTextSize
	local subtitleLabel = createHeaderLine(SUBTITLE_TOP, config.SubtitleHeight, panel)
	subtitleLabel.TextColor3 = ui.MutedTextColor

	local self: LoadoutChangeMenu = setmetatable({
		_host = host,
		_trackArea = createTrackArea(panel),
		_trackSize = Vector2.zero,
		_view = nil :: View?,
		_titleLabel = titleLabel,
		_subtitleLabel = subtitleLabel,
		_swipeLabel = createSwipeLabel(panel),
		_closeButton = createCloseButton(panel),
		_detail = createDetail(panel),
		_tracks = {} :: { [string]: LoadoutTrack.LoadoutTrack },
		_track = nil :: LoadoutTrack.LoadoutTrack?,
		_isTouch = false,
		_itemPressed = nil :: ((itemId: string) -> ())?,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutChangeMenu)

	self._connections = {
		UserInputService.InputChanged:Connect(function(input)
			onInputChanged(self, input)
		end),
		TouchInput.observe(function(isTouch)
			self._isTouch = isTouch
			refreshSwipe(self)
		end),
		host:GetPropertyChangedSignal("Size"):Connect(function()
			onHostResized(self)
		end),
		host:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			placeHeader(self)
		end),
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
			placeHeader(self)
		end),
	}
	onHostResized(self)

	return self
end

local function getTrack(
	self: LoadoutChangeMenu,
	slot: LoadoutConfig.Slot
): LoadoutTrack.LoadoutTrack
	local existing = self._tracks[slot]
	if existing then
		return existing
	end

	local track = LoadoutTrack.new(slot, self._trackSize, self._trackArea)
	track:onItemPressed(function(itemId)
		if self._itemPressed then
			self._itemPressed(itemId)
		end
	end)
	self._tracks[slot] = track

	return track
end

local function showHeader(self: LoadoutChangeMenu, view: View)
	local slotTitle = screenConfig.SlotTitles[view.slot]
	self._titleLabel.Text = (string.gsub(config.TitleText, "{slot}", slotTitle))
	self._subtitleLabel.Visible = view.shownLevel ~= nil
	self._subtitleLabel.Text = (
		string.gsub(config.LevelText, "{level}", tostring(view.shownLevel or view.level))
	)
end

-- Redesenha o slot do menu, sem mexer na rolagem
function LoadoutChangeMenu.show(self: LoadoutChangeMenu, view: View)
	self._view = view
	local track = getTrack(self, view.slot)
	for _, other in self._tracks do
		other:setVisible(other == track)
	end
	self._track = track
	track:show({
		viewedId = view.viewedId,
		equippedId = view.equippedId,
		level = view.level,
		isLocked = view.isLocked,
	})

	showHeader(self, view)
	refreshSwipe(self)
	self._detail:show({
		item = LoadoutCatalog.Items[view.viewedId],
		equipped = LoadoutCatalog.Items[view.equippedId],
		isLocked = view.isLocked(view.viewedId),
		price = view.price,
	})
end

-- Abre com a trilha já rolada até o item visto
function LoadoutChangeMenu.open(self: LoadoutChangeMenu, view: View)
	self._host.Visible = true
	placeHeader(self)
	self:show(view)
	if self._track then
		self._track:scrollTo(view.viewedId)
	end
end

function LoadoutChangeMenu.close(self: LoadoutChangeMenu)
	self._host.Visible = false
	self._detail:pause()
end

function LoadoutChangeMenu.isOpen(self: LoadoutChangeMenu): boolean
	return self._host.Visible
end

function LoadoutChangeMenu.setDeploying(self: LoadoutChangeMenu, isDeploying: boolean)
	self._detail:setDeploying(isDeploying)
end

function LoadoutChangeMenu.onClosePressed(self: LoadoutChangeMenu, callback: () -> ())
	table.insert(
		self._connections,
		self._closeButton.Activated:Connect(function()
			callback()
		end)
	)
end

-- Um callback só, que vale para as trilhas de todos os slots
function LoadoutChangeMenu.onItemPressed(self: LoadoutChangeMenu, callback: (itemId: string) -> ())
	self._itemPressed = callback
end

function LoadoutChangeMenu.onEquipPressed(self: LoadoutChangeMenu, callback: () -> ())
	self._detail:onEquipPressed(callback)
end

function LoadoutChangeMenu.onBuyPressed(self: LoadoutChangeMenu, callback: () -> ())
	self._detail:onBuyPressed(callback)
end

function LoadoutChangeMenu.Destroy(self: LoadoutChangeMenu)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	destroyTracks(self)
	self._view = nil
	self._itemPressed = nil
	self._detail:Destroy()
end

return LoadoutChangeMenu
