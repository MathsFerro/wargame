--!strict
-- Miniatura 3D de um cubo de terra, para o contador do HUD e o ícone da Caixa de Terra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local DirtCounterConfig = require(ReplicatedStorage.Shared.DirtCounterConfig)

-- Quem chama define o tamanho, a posição e o pai
local function createDirtCubeIcon(): ViewportFrame
	local settings = DirtCounterConfig.Icon
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Icon"
	viewport.BackgroundTransparency = 1
	viewport.Ambient = settings.Ambient
	viewport.LightColor = settings.LightColor
	viewport.LightDirection = settings.LightDirection

	local cube = Instance.new("Part")
	cube.Size = Vector3.one
	cube.Color = BlockConfig.Mound.Color
	cube.Material = BlockConfig.Mound.Material
	cube.Parent = viewport

	local camera = Instance.new("Camera")
	camera.FieldOfView = settings.FieldOfView
	camera.CFrame = CFrame.lookAt(settings.CameraDirection * settings.CameraDistance, Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	return viewport
end

return createDirtCubeIcon
