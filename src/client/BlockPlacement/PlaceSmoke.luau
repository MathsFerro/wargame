--!strict
-- Fumacinha em volta da base de um bloco recém-colocado. Só visual, sem colisão nem raios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local settings = BlockPlacementConfig.Smoke

type Puff = {
	part: Part,
	origin: Vector3,
	drift: Vector3,
}

type Effect = {
	puffs: { Puff },
	elapsed: number,
}

-- Do mais antigo para o mais novo
local activeEffects: { Effect } = {}
local updateConnection: RBXScriptConnection? = nil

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
	InitialSize = settings.MaxActive * settings.Count,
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

local function releaseEffect(index: number)
	local effect = table.remove(activeEffects, index) :: Effect
	for _, puff in effect.puffs do
		partPool:Release(puff.part)
	end
end

-- Uma única conexão move todos os efeitos, e só existe enquanto houver algum
local function updateEffects(deltaTime: number)
	for index = #activeEffects, 1, -1 do
		local effect = activeEffects[index]
		effect.elapsed += deltaTime
		local progress = effect.elapsed / settings.Duration
		if progress >= 1 then
			releaseEffect(index)
			continue
		end

		for _, puff in effect.puffs do
			movePuff(puff, progress)
		end
	end

	if #activeEffects == 0 and updateConnection then
		updateConnection:Disconnect()
		updateConnection = nil
	end
end

local function isTooFar(position: Vector3): boolean
	local camera = workspace.CurrentCamera

	return camera ~= nil and (camera.CFrame.Position - position).Magnitude > settings.MaxDistance
end

local PlaceSmoke = {}

function PlaceSmoke.play(blockPosition: Vector3)
	if GraphicsQuality.isLow() or isTooFar(blockPosition) then
		return
	end

	if #activeEffects >= settings.MaxActive then
		releaseEffect(1)
	end

	local puffs: { Puff } = {}
	for index = 1, settings.Count do
		local puff = createPuff(blockPosition, index)
		movePuff(puff, 0)
		table.insert(puffs, puff)
	end
	table.insert(activeEffects, { puffs = puffs, elapsed = 0 })

	if not updateConnection then
		updateConnection = RunService.Heartbeat:Connect(updateEffects)
	end
end

return table.freeze(PlaceSmoke)
