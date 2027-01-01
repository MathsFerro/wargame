--!strict
-- Miniatura 3D de um item, montada com as mesmas peças da 1ª pessoa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ViewModelBuilder = require(script.Parent.Parent.ViewModel.ViewModelBuilder)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

export type Options = {
	Framing: InventoryConfig.Framing?, -- no lugar do enquadramento do item
	AspectRatio: number?, -- largura sobre altura de onde a miniatura fica; sem ele, um quadrado
}

type State = {
	_viewport: ViewportFrame,
	_camera: Camera,
	_item: ViewModelConfig.Item,
	_framing: InventoryConfig.Framing,
	_aspectRatio: number,
}

local ItemIcon = {}
ItemIcon.__index = ItemIcon

export type ItemIcon = typeof(setmetatable({} :: State, ItemIcon))

-- Cantos das peças vistos com o giro da câmera, para o item ficar centralizado e inteiro
local function measure(item: ViewModelConfig.Item, rotation: CFrame): (Vector3, Vector3)
	local minimum = Vector3.one * math.huge
	local maximum = -minimum
	for _, spec in item.Parts do
		local half = spec.Size / 2
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				for _, z in { -1, 1 } do
					local corner = spec.Offset * (half * Vector3.new(x, y, z))
					local point = rotation:PointToObjectSpace(corner)
					minimum = minimum:Min(point)
					maximum = maximum:Max(point)
				end
			end
		end
	end

	return (minimum + maximum) / 2, (maximum - minimum) / 2
end

local function frameCamera(self: ItemIcon, extraRoll: number)
	local framing = self._framing
	local rotation = CFrame.Angles(0, framing.Yaw, 0)
		* CFrame.Angles(framing.Pitch, 0, 0)
		* CFrame.Angles(0, 0, framing.Roll + extraRoll)
	local center, half = measure(self._item, rotation)
	local tangent = math.tan(math.rad(InventoryConfig.Icon.FieldOfView / 2))
	-- O campo de visão é o vertical: na horizontal cabe mais quanto mais larga a miniatura
	local fitted = math.max(half.X / self._aspectRatio, half.Y)
	local distance = fitted / tangent / framing.Zoom + half.Z

	self._camera.CFrame = rotation + rotation:PointToWorldSpace(center + Vector3.zAxis * distance)
end

local function createViewport(parent: Instance): ViewportFrame
	local config = InventoryConfig.Icon
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Icon"
	viewport.AnchorPoint = Vector2.one / 2
	viewport.Position = UDim2.fromScale(0.5, 0.5)
	viewport.Size = UDim2.fromScale(config.Scale, config.Scale)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = config.Ambient
	viewport.LightColor = config.LightColor
	viewport.LightDirection = config.LightDirection
	viewport.ZIndex = 2
	viewport.Parent = parent

	return viewport
end

function ItemIcon.new(
	toolName: string,
	item: ViewModelConfig.Item,
	parent: Instance,
	options: Options?
): ItemIcon
	local icons = InventoryConfig.Icon
	local viewport = createViewport(parent)
	ViewModelBuilder.buildParts(item).Parent = viewport

	local camera = Instance.new("Camera")
	camera.FieldOfView = InventoryConfig.Icon.FieldOfView
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local self = setmetatable({
		_viewport = viewport,
		_camera = camera,
		_item = item,
		_framing = (options and options.Framing)
			or icons.Framings[toolName]
			or icons.DefaultFraming,
		_aspectRatio = (options and options.AspectRatio) or 1,
	}, ItemIcon)
	frameCamera(self, 0)

	return self
end

-- Equipado, o item cresce e inclina mais
function ItemIcon.setEquipped(self: ItemIcon, isEquipped: boolean)
	local config = InventoryConfig.Icon
	local scale = if isEquipped then config.EquippedScale else config.Scale
	self._viewport.Size = UDim2.fromScale(scale, scale)
	frameCamera(self, if isEquipped then config.EquippedRoll else 0)
end

function ItemIcon.setDimmed(self: ItemIcon, isDimmed: boolean)
	self._viewport.ImageTransparency = if isDimmed
		then InventoryConfig.DimmedIconTransparency
		else 0
end

-- Multiplica a cor da miniatura: branco a deixa como é, e um cinza a escurece sem mexer no fundo
function ItemIcon.setTint(self: ItemIcon, color: Color3)
	self._viewport.ImageColor3 = color
end

function ItemIcon.Destroy(self: ItemIcon)
	self._viewport:Destroy()
end

return ItemIcon
