--!strict
-- Efeito de quebra: uma cópia do bloco encolhe e pedacinhos voam. Só visual, sem colisão nem raios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local settings = BlockConfig.Pop

type Debris = {
	part: Part,
	origin: Vector3,
	velocity: Vector3,
}

local random = Random.new()

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "BlockPopEffects"
effectsFolder.Parent = workspace

local function createPart(): Part
	local part = Instance.new("Part")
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

local function acquirePart(
	brokenBlock: BlockConfig.BrokenBlock,
	size: Vector3,
	cframe: CFrame
): Part
	local part = partPool:Acquire()
	part.Size = size
	part.CFrame = cframe
	part.Color = brokenBlock.color
	part.Material = brokenBlock.material

	return part
end

local function shrinkCopy(brokenBlock: BlockConfig.BrokenBlock)
	local copy = acquirePart(brokenBlock, brokenBlock.size, brokenBlock.cframe)
	local spring = SpringModule.new(brokenBlock.size, settings.ShrinkSpring)
	spring:Bind(function(size)
		copy.Size = size
	end)
	spring:SetTarget(Vector3.zero)

	task.delay(settings.ShrinkDuration, function()
		spring:Destroy()
		partPool:Release(copy)
	end)
end

local function createDebris(brokenBlock: BlockConfig.BrokenBlock): Debris
	local spread = brokenBlock.size * settings.DebrisSpreadRatio
	local origin = brokenBlock.cframe:PointToWorldSpace(
		Vector3.new(
			random:NextNumber(-spread.X, spread.X),
			random:NextNumber(-spread.Y, spread.Y),
			random:NextNumber(-spread.Z, spread.Z)
		)
	)
	local angle = random:NextNumber(0, 2 * math.pi)
	local speed = random:NextNumber(settings.DebrisMinSpeedRatio, 1) * settings.DebrisSpeed
	local velocity = Vector3.new(
		math.cos(angle) * speed,
		random:NextNumber(settings.DebrisMinSpeedRatio, 1) * settings.DebrisLift,
		math.sin(angle) * speed
	)
	local size = Vector3.one * settings.DebrisSize

	return {
		part = acquirePart(brokenBlock, size, CFrame.new(origin)),
		origin = origin,
		velocity = velocity,
	}
end

local function scatterDebris(brokenBlock: BlockConfig.BrokenBlock)
	local pieces: { Debris } = {}
	for _ = 1, settings.DebrisCount do
		table.insert(pieces, createDebris(brokenBlock))
	end

	local gravity = Vector3.new(0, -settings.DebrisGravity, 0)
	local elapsed = 0
	local connection: RBXScriptConnection

	connection = RunService.Heartbeat:Connect(function(deltaTime)
		elapsed += deltaTime

		if elapsed >= settings.DebrisDuration then
			connection:Disconnect()
			for _, piece in pieces do
				partPool:Release(piece.part)
			end
			return
		end

		local fall = gravity * (elapsed * elapsed / 2)
		for _, piece in pieces do
			piece.part.Position = piece.origin + piece.velocity * elapsed + fall
		end
	end)
end

local BlockPop = {}

-- Só os pedacinhos, para quando nada quebra. O gráfico "Low" os desliga
function BlockPop.scatter(brokenBlock: BlockConfig.BrokenBlock)
	if not GraphicsQuality.isLow() then
		scatterDebris(brokenBlock)
	end
end

-- order é a posição do bloco na quebra em grupo, a partir de 1
function BlockPop.play(brokenBlock: BlockConfig.BrokenBlock, order: number)
	if not brokenBlock.isHollow and order <= settings.MaxShrinkBlocks then
		shrinkCopy(brokenBlock)
	end
	if order <= settings.MaxDebrisBlocks then
		BlockPop.scatter(brokenBlock)
	end
end

return table.freeze(BlockPop)
