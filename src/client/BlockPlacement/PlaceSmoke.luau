--!strict
-- Fumacinha em volta da base de um bloco recém-colocado. Só visual, sem colisão nem raios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local settings = BlockPlacementConfig.Smoke

type Puff = {
	part: Part,
	origin: Vector3,
	drift: Vector3,
}

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "BlockSmokeEffects"
effectsFolder.Parent = workspace

local function createPart(): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.SmoothPlastic
	part.Color = settings.Color
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false

	return part
end

local partPool = ObjectPoolModule.new({
	Create = createPart,
	OnAcquire = function(part: Part)
		part.Parent = effectsFolder
	end,
	OnRelease = function(part: Part)
		part.Parent = nil
	end,
	InitialSize = settings.PoolSize,
})

-- Espalhadas em círculo na borda da base, para o bloco não as esconder
local function createPuff(blockPosition: Vector3, index: number): Puff
	local angle = 2 * math.pi * index / settings.Count
	local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
	local halfSize = BlockConfig.BlockSize / 2
	local origin = blockPosition + outward * halfSize - Vector3.yAxis * halfSize

	return {
		part = partPool:Acquire(),
		origin = origin,
		drift = outward * settings.Spread + Vector3.yAxis * settings.Rise,
	}
end

-- progress vai de 0 a 1: rápida no começo, depois freia, cresce e some
local function movePuff(puff: Puff, progress: number)
	local eased = 1 - (1 - progress) ^ 2
	local size = settings.StartSize + (settings.EndSize - settings.StartSize) * eased

	puff.part.Size = Vector3.one * size
	puff.part.Position = puff.origin + puff.drift * eased
	puff.part.Transparency = settings.Transparency + (1 - settings.Transparency) * progress
end

local PlaceSmoke = {}

function PlaceSmoke.play(blockPosition: Vector3)
	local puffs: { Puff } = {}
	for index = 1, settings.Count do
		local puff = createPuff(blockPosition, index)
		movePuff(puff, 0)
		table.insert(puffs, puff)
	end

	local elapsed = 0
	local connection: RBXScriptConnection

	connection = RunService.Heartbeat:Connect(function(deltaTime)
		elapsed += deltaTime
		local progress = elapsed / settings.Duration

		if progress >= 1 then
			connection:Disconnect()
			for _, puff in puffs do
				partPool:Release(puff.part)
			end
			return
		end

		for _, puff in puffs do
			movePuff(puff, progress)
		end
	end)
end

return table.freeze(PlaceSmoke)
