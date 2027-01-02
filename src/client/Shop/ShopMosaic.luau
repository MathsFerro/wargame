--!strict
-- Mosaico fixo da aba da loja: o VIP à esquerda, na altura toda e, à direita, o Starter Pack, os dois
-- 2x XP lado a lado e os quatro blocos pequenos (terra em dobro, mais terra e os Self-revive). Só
-- monta os blocos: preços, posse e animações são do ShopPanel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
local BOOST_TOP = mosaic.StarterPackHeight + mosaic.Gap
local SMALL_TOP = BOOST_TOP + mosaic.BoostHeight + mosaic.Gap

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
	doubleDirt: ShopContent.PassButtons,
	dirtCapacity: DirtCapacity,
}

-- O que os blocos vão juntando para as animações e para os preços
type Collected = {
	animated: ShopContent.Animated,
	offers: { ShopContent.Offer },
}

type SmallTiles = {
	size: Vector2,
	cells: { Frame }, -- da esquerda para a direita
}

local ShopMosaic = {}

local function createCell(position: Vector2, size: Vector2, parent: Instance): Frame
	local cell = Instance.new("Frame")
	cell.BackgroundTransparency = 1
	cell.Position = UDim2.fromOffset(position.X, position.Y)
	cell.Size = UDim2.fromOffset(size.X, size.Y)
	cell.Parent = parent

	return cell
end

local function addVip(
	collected: Collected,
	size: Vector2,
	parent: Instance
): (ShopContent.PassButtons, ShopContent.Badge)
	local tileSize = Vector2.new(mosaic.VipWidth, size.Y)
	local tile = ShopVipTile.create(tileSize, createCell(Vector2.zero, tileSize, parent))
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
	size: Vector2,
	parent: Instance
): (ShopContent.PassButtons, ShopContent.Badge)
	local tileSize = Vector2.new(size.X - RIGHT_LEFT, mosaic.StarterPackHeight)
	local cell = createCell(Vector2.new(RIGHT_LEFT, 0), tileSize, parent)
	local tile = ShopStarterPackTile.create(tileSize, cell)
	local animated = collected.animated
	table.insert(animated.blocks, tile.block)
	table.insert(animated.icons, tile.icon)
	table.insert(animated.badges, tile.badge)

	return tile.buttons, tile.badge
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
local function addBoosts(collected: Collected, size: Vector2, parent: Instance)
	local tileSize = Vector2.new((size.X - RIGHT_LEFT - mosaic.Gap) / 2, mosaic.BoostHeight)
	local rationLeft = RIGHT_LEFT + tileSize.X + mosaic.Gap
	addBoost(collected, {
		size = tileSize,
		productKey = ShopConfig.BoostProductKey,
		title = texts.BoostTitle,
		detail = texts.BoostDetail,
		iconColor = ShopConfig.BoostColor,
		createIcon = ShopIcons.createPerson,
	}, createCell(Vector2.new(RIGHT_LEFT, BOOST_TOP), tileSize, parent))
	addBoost(collected, {
		size = tileSize,
		productKey = ShopConfig.RationProductKey,
		title = texts.RationTitle,
		detail = texts.RationDetail,
		iconColor = ShopConfig.RationColor,
		createIcon = ShopIcons.createTeam,
		hasShine = true,
	}, createCell(Vector2.new(rationLeft, BOOST_TOP), tileSize, parent))
end

local function createSmallTiles(size: Vector2, parent: Instance): SmallTiles
	local gaps = mosaic.Gap * (SMALL_TILE_COUNT - 1)
	local tileSize =
		Vector2.new((size.X - RIGHT_LEFT - gaps) / SMALL_TILE_COUNT, size.Y - SMALL_TOP)
	local cells: { Frame } = {}
	for index = 1, SMALL_TILE_COUNT do
		local left = RIGHT_LEFT + (index - 1) * (tileSize.X + mosaic.Gap)
		cells[index] = createCell(Vector2.new(left, SMALL_TOP), tileSize, parent)
	end

	return { size = tileSize, cells = cells }
end

local function addSmall(collected: Collected, tile: ShopSmallTile.SmallTile)
	table.insert(collected.animated.blocks, tile.block)
	table.insert(collected.animated.icons, tile.icon)
end

local function addDoubleDirt(collected: Collected, tiles: SmallTiles): ShopContent.PassButtons
	local tile = ShopSmallTile.create({
		size = tiles.size,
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
		size = tiles.size,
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
			size = tiles.size,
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

-- size: a medida de desenho da área da aba. A ordem de criação é a da entrada dos blocos
function ShopMosaic.create(size: Vector2, parent: Instance): Content
	local collected: Collected = {
		animated = { blocks = {}, icons = {}, badges = {}, shines = {} },
		offers = {},
	}
	local vip, vipBadge = addVip(collected, size, parent)
	local starterPack, starterPackBadge = addStarterPack(collected, size, parent)
	addBoosts(collected, size, parent)

	local smallTiles = createSmallTiles(size, parent)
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
		doubleDirt = doubleDirt,
		dirtCapacity = dirtCapacity,
	}
end

return table.freeze(ShopMosaic)
