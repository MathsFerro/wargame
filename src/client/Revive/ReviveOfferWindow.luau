--!strict
-- Menu de compra da tela de morte, de quem está sem Self-revive: janela no centro da tela com os
-- cards dos dois pacotes, iguais aos da loja e com as mesmas animações. Só mostra e avisa: quem para
-- o respawn e pede a compra é o ReviveButton.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local SettingsState = require(script.Parent.Parent.Settings.SettingsState)
local ShopAnimations = require(script.Parent.Parent.Shop.ShopAnimations)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.Parent.Shop.ShopContent)
local ShopOffers = require(script.Parent.Parent.Shop.ShopOffers)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = ReviveConfig.Menu
local menu = SettingsConfig.Menu

local WINDOW_SIZE =
	Vector2.new(config.Width, config.HeaderHeight + ShopConfig.MinTileHeight + config.Padding * 2)

export type ReviveOfferWindow = {
	show: () -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	-- O toque no botão de compra de um pacote
	onChosen: (callback: (productKey: string) -> ()) -> (),
	-- O toque no botão de fechar
	onClosePressed: (callback: () -> ()) -> (),
}

local ReviveOfferWindow = {}

-- Cobre o aparelho inteiro e engole os toques, para os botões da tela de morte não reagirem por
-- baixo
local function createBackdrop(parent: Instance): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = ui.BackdropColor
	backdrop.BackgroundTransparency = ui.BackdropTransparency
	backdrop.BorderSizePixel = 0
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	-- Solta o cursor preso pela 1ª pessoa
	backdrop.Modal = true
	backdrop.Parent = parent

	return backdrop
end

local function createHeader(window: Instance): TextButton
	local header = SettingsElements.createFrame(ui.HeaderColor, 0, window)
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, config.HeaderHeight)

	local title = SettingsElements.createLabel(config.Title, menu.TitleTextSize, header)
	title.FontFace = menu.TitleFont
	title.Position = UDim2.fromOffset(menu.Padding, 0)
	title.Size = UDim2.new(1, -menu.Padding * 2 - menu.ButtonSize, 1, 0)

	return SettingsElements.createCloseButton(header)
end

-- Uma célula por pacote, lado a lado, abaixo do cabeçalho
local function createCells(window: Instance): { Frame }
	local cells: { Frame } = {}
	for column = 0, 1 do
		local cell = SettingsElements.createFrame(ui.BodyColor, 1, window)
		cell.Position = UDim2.new(
			column / 2,
			if column == 0 then config.Padding else config.Gap / 2,
			0,
			config.HeaderHeight + config.Padding
		)
		cell.Size = UDim2.new(0.5, -config.Padding - config.Gap / 2, 0, ShopConfig.MinTileHeight)
		table.insert(cells, cell)
	end

	return cells
end

-- Cresce com o HUD nas telas grandes e encolhe para caber nas pequenas
local function fitWindow(screen: ScreenGui, scale: UIScale)
	local available = screen.AbsoluteSize * config.ScreenFraction
	local fitting = math.min(available.X / WINDOW_SIZE.X, available.Y / WINDOW_SIZE.Y)

	scale.Scale = math.min(fitting, math.max(1, ScreenScaleModule.getScale()))
end

-- Fica durante a sessão inteira
function ReviveOfferWindow.mount(playerGui: Instance): ReviveOfferWindow
	local screen = Instance.new("ScreenGui")
	screen.Name = "ReviveOffers"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })
	local window = SettingsElements.createCard(ui.BodyColor, backdrop)
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(WINDOW_SIZE.X, WINDOW_SIZE.Y)

	local scale = Instance.new("UIScale")
	scale.Parent = window

	local closeButton = createHeader(window)
	local cards = ShopContent.createReviveCards(createCells(window))
	local animations = ShopAnimations.new({
		blocks = cards.blocks,
		icons = cards.icons,
		badges = cards.badges,
		shines = cards.shines,
	})
	screen.Parent = playerGui

	local function refresh()
		if screen.Enabled then
			ShopOffers.refresh(cards.offers)
		end
	end

	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		fitWindow(screen, scale)
	end)
	fitWindow(screen, scale)
	ProductServiceClient.onChanged(refresh)
	SettingsState.onChanged(function(name)
		if name == "GraphicsQuality" then
			animations:refreshQuality()
		end
	end)

	return table.freeze({
		show = function()
			screen.Enabled = true
			refresh()
			animations:play()
		end,
		hide = function()
			animations:stop()
			screen.Enabled = false
		end,
		isOpen = function(): boolean
			return screen.Enabled
		end,
		onChosen = function(callback: (productKey: string) -> ())
			for _, offer in cards.offers do
				offer.buyButton.Activated:Connect(function()
					callback(offer.productKey)
				end)
			end
		end,
		onClosePressed = function(callback: () -> ())
			closeButton.Activated:Connect(callback)
		end,
	})
end

return table.freeze(ReviveOfferWindow)
