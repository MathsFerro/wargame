--!strict
-- Mostra a barreira do limite do mapa como um campo de força, só para quem chega perto dela.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BarrierGlow = require(script.Parent.BarrierGlow)
local BarrierHexagons = require(script.Parent.BarrierHexagons)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local MapBarrierConfig = require(ReplicatedStorage.Shared.MapBarrierConfig)

local FADE_RANGE = MapBarrierConfig.VisibleDistance - MapBarrierConfig.FullDistance
-- O contorno do mapa é o do volume da terra, o mesmo em todos os mapas
local HALF_SIZE = BlockConfig.Mound.BlockCount * BlockConfig.BlockSize / 2

type Side = {
	wall: CFrame, -- no meio da barreira, em Y = 0, olhando para dentro do mapa
	halfLength: number,
	folder: Folder, -- fora do workspace enquanto o campo não aparece
	hexagons: BarrierHexagons.BarrierHexagons,
	glow: BarrierGlow.BarrierGlow,
}

local player = Players.LocalPlayer

local container = Instance.new("Folder")
container.Name = "MapBarrierField"
container.Parent = workspace

local function createSide(direction: Vector3): Side
	local distance = math.abs(direction:Dot(HALF_SIZE)) - MapBarrierConfig.Inset
	local along = direction:Cross(Vector3.yAxis)
	local wall = CFrame.lookAlong(direction * distance, -direction)
	local halfLength = math.abs(along:Dot(HALF_SIZE))
	local folder = Instance.new("Folder")

	return {
		wall = wall,
		halfLength = halfLength,
		folder = folder,
		hexagons = BarrierHexagons.new(wall, halfLength, folder),
		glow = BarrierGlow.new(wall, folder),
	}
end

local sides: { Side } = {
	createSide(Vector3.xAxis),
	createSide(-Vector3.xAxis),
	createSide(Vector3.zAxis),
	createSide(-Vector3.zAxis),
}

local function findPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	return if root and root:IsA("BasePart") then root.Position else nil
end

local function hide(side: Side)
	if side.folder.Parent then
		side.folder.Parent = nil
	end
end

local function updateSide(side: Side, position: Vector3, now: number)
	local point = side.wall:PointToObjectSpace(position)
	-- Quem olha para dentro do mapa tem o jogador à frente, em -Z
	local distance = math.abs(point.Z)
	local strength = math.clamp((MapBarrierConfig.VisibleDistance - distance) / FADE_RANGE, 0, 1)
	if strength <= 0 then
		hide(side)
		return
	end

	local center = Vector2.new(point.X, point.Y)
	side.hexagons:update(center, strength, now)
	side.glow:update(center, strength)
	if not side.folder.Parent then
		side.folder.Parent = container
	end
end

RunService.RenderStepped:Connect(function()
	local position = findPosition()
	local now = os.clock()
	for _, side in sides do
		if position then
			updateSide(side, position, now)
		else
			hide(side)
		end
	end
end)
