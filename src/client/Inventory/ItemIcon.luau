--!strict
-- Miniatura de um item: a imagem "adesivo" gerada a partir do modelo dele (ItemIconConfig).

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ItemIconConfig = require(ReplicatedStorage.Shared.ItemIconConfig)

export type Options = {
	Framing: InventoryConfig.Framing?, -- no lugar do enquadramento do item
	AspectRatio: number?, -- largura sobre altura de onde a miniatura fica; sem ele, um quadrado
}

type State = {
	_holder: Frame,
	_image: ImageLabel,
	_imageRatio: number, -- largura sobre altura da imagem
	_framing: InventoryConfig.Framing,
	_aspectRatio: number,
}

-- Largura bem maior que a de qualquer imagem: quem limita o tamanho é a altura
local FREE_WIDTH_SCALE = 10
local SQUARE_RATIO = 1

local ItemIcon = {}
ItemIcon.__index = ItemIcon

export type ItemIcon = typeof(setmetatable({} :: State, ItemIcon))

local warnedItems: { [string]: boolean } = {}

-- Sem isso, cada imagem só é baixada quando aparece, e o cartão fica vazio por um instante
local function preloadIcons()
	local images: { string } = {}
	for _, icon in ItemIconConfig do
		if icon.Image ~= "" then
			table.insert(images, icon.Image)
		end
	end

	local isLoaded, message = pcall(function()
		ContentProvider:PreloadAsync(images)
	end)
	if not isLoaded then
		warn(`falha ao pré-carregar as miniaturas dos itens: {message}`)
	end
end

task.spawn(preloadIcons)

local function findIcon(toolName: string): ItemIconConfig.Icon?
	local icon = ItemIconConfig[toolName]
	if icon and icon.Image ~= "" then
		return icon
	end
	if not warnedItems[toolName] then
		warnedItems[toolName] = true
		warn(`item "{toolName}" sem miniatura no ItemIconConfig (tools/models/build.js icons)`)
	end

	return nil
end

-- Inclina a imagem e a deixa do maior tamanho que, inclinada, ainda cabe no lugar dela
local function frameImage(self: ItemIcon, extraRoll: number)
	local roll = self._framing.Roll + extraRoll
	local cosine = math.abs(math.cos(roll))
	local sine = math.abs(math.sin(roll))
	local ratio = self._imageRatio
	-- Em alturas do lugar. Inclinada, a imagem ocupa (ratio * cos + sin) alturas dela na
	-- horizontal e (ratio * sin + cos) na vertical
	local height = self._framing.Zoom
		* math.min(self._aspectRatio / (ratio * cosine + sine), 1 / (ratio * sine + cosine))

	self._image.Size = UDim2.fromScale(FREE_WIDTH_SCALE, height)
	-- O Rotation da interface gira no sentido horário
	self._image.Rotation = -math.deg(roll)
end

local function createHolder(parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(InventoryConfig.Icon.Scale, InventoryConfig.Icon.Scale)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 2
	holder.Parent = parent

	return holder
end

local function createImage(imageRatio: number, holder: Frame): ImageLabel
	local image = Instance.new("ImageLabel")
	image.Name = "Image"
	image.AnchorPoint = Vector2.one / 2
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.BackgroundTransparency = 1
	image.ZIndex = 2
	image.Parent = holder

	-- A largura sai da altura, para a imagem nunca esticar
	local constraint = Instance.new("UIAspectRatioConstraint")
	constraint.AspectRatio = imageRatio
	constraint.DominantAxis = Enum.DominantAxis.Height
	constraint.Parent = image

	return image
end

function ItemIcon.new(toolName: string, parent: Instance, options: Options?): ItemIcon
	local icons = InventoryConfig.Icon
	local icon = findIcon(toolName)
	local imageRatio = if icon then icon.AspectRatio else SQUARE_RATIO
	local holder = createHolder(parent)
	local image = createImage(imageRatio, holder)
	image.Image = if icon then icon.Image else ""

	local self = setmetatable({
		_holder = holder,
		_image = image,
		_imageRatio = imageRatio,
		_framing = (options and options.Framing)
			or icons.Framings[toolName]
			or icons.DefaultFraming,
		_aspectRatio = (options and options.AspectRatio) or SQUARE_RATIO,
	}, ItemIcon)
	frameImage(self, 0)

	return self
end

-- Equipado, o item cresce e inclina mais
function ItemIcon.setEquipped(self: ItemIcon, isEquipped: boolean)
	local config = InventoryConfig.Icon
	local scale = if isEquipped then config.EquippedScale else config.Scale
	self._holder.Size = UDim2.fromScale(scale, scale)
	frameImage(self, if isEquipped then config.EquippedRoll else 0)
end

function ItemIcon.setDimmed(self: ItemIcon, isDimmed: boolean)
	self._image.ImageTransparency = if isDimmed then InventoryConfig.DimmedIconTransparency else 0
end

-- Multiplica a cor da miniatura: branco a deixa como é, e um cinza a escurece sem mexer no fundo
function ItemIcon.setTint(self: ItemIcon, color: Color3)
	self._image.ImageColor3 = color
end

function ItemIcon.Destroy(self: ItemIcon)
	self._holder:Destroy()
end

return ItemIcon
