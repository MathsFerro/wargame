--!strict
-- A foto de um mapa como fundo, cortada para preencher sem distorcer, com um véu escuro por cima.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

local MapImage = {}

local function createLayer(className: string, parent: Instance): GuiObject
	local layer = Instance.new(className) :: GuiObject
	layer.Size = UDim2.fromScale(1, 1)
	layer.BorderSizePixel = 0

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, menu.CornerRadius)
	corner.Parent = layer
	layer.Parent = parent

	return layer
end

-- Ocupa parent inteiro nos ZIndex 1 e 2. nil, sem criar nada, se o mapa não tem foto
function MapImage.create(map: MapConfig.Map, veilTransparency: number, parent: Instance): Instance?
	if map.Image == "" then
		return nil
	end

	local image = createLayer("ImageLabel", parent) :: ImageLabel
	image.BackgroundTransparency = 1
	image.Image = map.Image
	image.ScaleType = Enum.ScaleType.Crop

	local veil = createLayer("Frame", image)
	veil.BackgroundColor3 = ui.BorderColor
	veil.BackgroundTransparency = veilTransparency

	return image
end

-- Baixa as fotos antes de serem necessárias. Pausa a thread
function MapImage.preload()
	local images = {}
	for _, map in MapConfig.Maps do
		if map.Image ~= "" then
			local image = Instance.new("ImageLabel")
			image.Image = map.Image
			table.insert(images, image)
		end
	end
	if #images == 0 then
		return
	end

	local isOk, message = pcall(ContentProvider.PreloadAsync, ContentProvider, images)
	if not isOk then
		warn(`[Map] falha ao pré-carregar as fotos: {message}`)
	end
	for _, image in images do
		image:Destroy()
	end
end

return table.freeze(MapImage)
