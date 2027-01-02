--!strict
-- Mosaico fixo da aba da loja: o VIP à esquerda, na altura toda e, à direita, o Starter Pack, os dois
-- 2x XP lado a lado e os quatro blocos pequenos (terra em dobro, mais terra e os Self-revive). Só
-- monta os blocos: preços, posse e animações são do ShopPanel. A largura é de medida fixa; a altura
-- acompanha a área, e as três fileiras da direita dividem por igual o que sobrar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local ShopBoostTile = require(script.Parent.ShopBoostTile)
local ShopConfig = require(ReplicatedStorage.Shared.ShopConfig)
local ShopContent = require(script.Parent.ShopContent)
local ShopIcons = require(script.Parent.ShopIcons)
local ShopSmallTile = require(script.Parent.ShopSmallTile)
local ShopStarterPackTile = require(script.Parent.ShopStarterPackTile)
local ShopTileParts = require(script.Parent.ShopTileParts)
local ShopVipTile = require(script.Parent.ShopVipTile)

local mosaic = ShopConfig.Mosaic
local texts = ShopConfig.Texts

local SMALL_TILE_COUNT = 2 + #ShopConfig.SelfReviveOffers
local RIGHT_LEFT = mosaic.VipWidth + mosaic.Gap
local RIGHT_WIDTH = LoadoutConfig.Screen.DesignSize.X - RIGHT_LEFT

type Row = {
	top: UDim,
	height: UDim,
}

-- As fileiras da direita, de cima para baixo, com a altura mínima de cada uma
local function createRows(heights: { number }): { Row }
	local usedHeight = mosaic.Gap * (#heights - 1)
	for _, height in heights do
		usedHeight += height
	end

	local share = 1 / #heights
	local rows: { Row } = {}
	local top = UDim.new(0, 0)
	for index, height in heights do
		local rowHeight = UDim.new(share, height - usedHeight * share)
		rows[index] = { top = top, height = rowHeight }
		top += rowHeight + UDim.new(0, mosaic.Gap)
	end

	return rows
end

local ROWS = createRows({ mosaic.StarterPackHeight, mosaic.BoostHeight, mosaic.SmallHeight })
local STARTER_PACK_ROW, BOOST_ROW, SMALL_ROW = ROWS[1], ROWS[2], ROWS[3]
local FULL_HEIGHT: Row = { top = UDim.new(0, 0), height = UDim.new(1, 0) }

-- O passo e o máximo mudam a cada compra
export type DirtCapacity = {
	detail: TextLabel,
	buttons: ShopContent.PassButtons,
}

export type Content = {
	animated: ShopContent.Animated,
	offers: { ShopContent.Offer },
	vip: ShopContent.PassButtons,
	vipBadge: ShopContent.Badge,
	starterPack: ShopContent.PassButtons,
	starterPackBadge: ShopContent.Badge,
	starterPackSeparatePrice: TextLabel,
	doubleDirt: ShopContent.PassButtons,
	dirtCapacity: DirtCapacity,
}

-- O que os blocos vão juntando para as animações e para os preços
type Collected = {
	animated: ShopContent.Animated,
	offers: { ShopContent.Offer },
}

type SmallTiles = {
	width: number,
	cells: { Frame }, -- da esquerda para a direita
}

local ShopMosaic = {}

local function createCell(left: number, width: number, row: Row, parent: Instance): Frame
	local cell = Instance.new("Frame")
	cell.BackgroundTransparency = 1
	cell.Position = UDim2.new(UDim.new(0, left), row.top)
	cell.Size = UDim2.new(UDim.new(0, width), row.height)
	cell.Parent = parent

	return cell
end

local function addVip(
	collected: Collected,
	parent: Instance
): (ShopContent.PassButtons, ShopContent.Badge)
	local tile = ShopVipTile.create(createCell(0, mosaic.VipWidth, FULL_HEIGHT, parent))
	local animated = collected.animated
	table.insert(animated.blocks, tile.block)
	table.insert(animated.icons, tile.icon)
	table.insert(animated.badges, tile.badge)
	table.insert(animated.shines, tile.shine)
	animated.glowBorder = tile.border

	return tile.buttons, tile.badge
end

local function addStarterPack(
	collected: Collected,
	parent: Instance
): (ShopContent.PassButtons, ShopContent.Badge, TextLabel)
	local cell = createCell(RIGHT_LEFT, RIGHT_WIDTH, STARTER_PACK_ROW, parent)
	local tile = ShopStarterPackTile.create(RIGHT_WIDTH, cell)
	local animated = collected.animated
	table.insert(animated.blocks, tile.block)
	table.insert(animated.icons, tile.icon)
	table.insert(animated.badges, tile.badge)

	return tile.buttons, tile.badge, tile.separatePrice
end

local function addBoost(collected: Collected, options: ShopBoostTile.Options, cell: Frame)
	local tile = ShopBoostTile.create(options, cell)
	local animated = collected.animated
	table.insert(animated.blocks, tile.block)
	table.insert(animated.icons, tile.icon)
	table.insert(collected.offers, tile.offer)
	if tile.shine then
		table.insert(animated.shines, tile.shine)
	end
end

-- O pessoal à esquerda e o do time à direita, para a diferença ficar clara
local function addBoosts(collected: Collected, parent: Instance)
	local width = (RIGHT_WIDTH - mosaic.Gap) / 2
	local rationLeft = RIGHT_LEFT + width + mosaic.Gap
	addBoost(collected, {
		width = width,
		productKey = ShopConfig.BoostProductKey,
		title = texts.BoostTitle,
		detail = texts.BoostDetail,
		iconColor = ShopConfig.BoostColor,
		createIcon = ShopIcons.createPerson,
	}, createCell(RIGHT_LEFT, width, BOOST_ROW, parent))
	addBoost(collected, {
		width = width,
		productKey = ShopConfig.RationProductKey,
		title = texts.RationTitle,
		detail = texts.RationDetail,
		iconColor = ShopConfig.RationColor,
		createIcon = ShopIcons.createTeam,
		hasShine = true,
	}, createCell(rationLeft, width, BOOST_ROW, parent))
end

local function createSmallTiles(parent: Instance): SmallTiles
	local gaps = mosaic.Gap * (SMALL_TILE_COUNT - 1)
	local width = (RIGHT_WIDTH - gaps) / SMALL_TILE_COUNT
	local cells: { Frame } = {}
	for index = 1, SMALL_TILE_COUNT do
		local left = RIGHT_LEFT + (index - 1) * (width + mosaic.Gap)
		cells[index] = createCell(left, width, SMALL_ROW, parent)
	end

	return { width = width, cells = cells }
end

local function addSmall(collected: Collected, tile: ShopSmallTile.SmallTile)
	table.insert(collected.animated.blocks, tile.block)
	table.insert(collected.animated.icons, tile.icon)
end

local function addDoubleDirt(collected: Collected, tiles: SmallTiles): ShopContent.PassButtons
	local tile = ShopSmallTile.create({
		width = tiles.width,
		name = "DoubleDirt",
		title = texts.DoubleDirtTitle,
		detail = texts.DoubleDirtDetail,
		createIcon = ShopIcons.createShovel,
		iconScale = mosaic.SmallIconScale,
	}, tiles.cells[1])
	addSmall(collected, tile)

	return ShopTileParts.createPassButtons(tile.placement)
end

-- A linha de estado, com o passo e o máximo, vem do DirtCapacityOffer
local function addDirtCapacity(collected: Collected, tiles: SmallTiles): DirtCapacity
	local tile = ShopSmallTile.create({
		width = tiles.width,
		name = "DirtCapacity",
		title = texts.DirtTitle,
		createIcon = ShopIcons.createDirtCubes,
		iconScale = mosaic.SmallIconScale,
	}, tiles.cells[2])
	addSmall(collected, tile)

	return { detail = tile.detail, buttons = ShopTileParts.createPassButtons(tile.placement) }
end

-- Um bloco por pacote, na ordem do ShopConfig, depois dos dois de terra. A linha de estado é o saldo
local function addRevives(collected: Collected, tiles: SmallTiles)
	local firstCell = SMALL_TILE_COUNT - #ShopConfig.SelfReviveOffers
	for index, settings in ShopConfig.SelfReviveOffers do
		local tile = ShopSmallTile.create({
			width = tiles.width,
			name = settings.ProductKey,
			title = settings.Name,
			createIcon = ShopIcons.createSyringe,
			iconScale = mosaic.SmallSyringeScale,
			hasSaving = settings.ComparedTo ~= nil,
		}, tiles.cells[firstCell + index])
		addSmall(collected, tile)

		local buyButton, comingSoon = ShopTileParts.createOfferButtons(tile.placement)
		local offer: ShopContent.Offer = {
			productKey = settings.ProductKey,
			buyButton = buyButton,
			comingSoon = comingSoon,
			balance = tile.detail,
		}
		if settings.ComparedTo then
			local saving = ShopSmallTile.createSaving(settings.ComparedTo, tile.block)
			offer.saving = saving
			table.insert(collected.animated.badges, saving.badge)
			table.insert(collected.animated.shines, saving.shine)
		end
		table.insert(collected.offers, offer)
	end
end

-- A ordem de criação é a da entrada dos blocos
function ShopMosaic.create(parent: Instance): Content
	local collected: Collected = {
		animated = { blocks = {}, icons = {}, badges = {}, shines = {} },
		offers = {},
	}
	local vip, vipBadge = addVip(collected, parent)
	local starterPack, starterPackBadge, starterPackSeparatePrice =
		addStarterPack(collected, parent)
	addBoosts(collected, parent)

	local smallTiles = createSmallTiles(parent)
	local doubleDirt = addDoubleDirt(collected, smallTiles)
	local dirtCapacity = addDirtCapacity(collected, smallTiles)
	addRevives(collected, smallTiles)

	return {
		animated = collected.animated,
		offers = collected.offers,
		vip = vip,
		vipBadge = vipBadge,
		starterPack = starterPack,
		starterPackBadge = starterPackBadge,
		starterPackSeparatePrice = starterPackSeparatePrice,
		doubleDirt = doubleDirt,
		dirtCapacity = dirtCapacity,
	}
end

return table.freeze(ShopMosaic)
