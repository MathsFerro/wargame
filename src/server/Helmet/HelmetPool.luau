--!strict
-- Capacetes reaproveitados, parados só em memória (sem Parent).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HelmetConfig = require(ReplicatedStorage.Shared.HelmetConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

-- Onde cada peça fica em relação ao Handle
type Offsets = { [BasePart]: CFrame }

local offsetsByHelmet: { [Accessory]: Offsets } = {}
local pool: ObjectPoolModule.ObjectPool<Accessory>? = nil

local HelmetPool = {}

local function getHandle(helmet: Accessory): BasePart?
	local handle = helmet:FindFirstChild("Handle")

	return if handle and handle:IsA("BasePart") then handle else nil
end

-- A queda do mapa ou a destruição do corpo podem levar o capacete inteiro ou só algumas peças
local function isComplete(helmet: Accessory): boolean
	local offsets = offsetsByHelmet[helmet]
	if not offsets or not getHandle(helmet) then
		return false
	end

	for part in offsets do
		if part.Parent ~= helmet then
			return false
		end
	end

	return true
end

local function readOffsets(helmet: Accessory): Offsets
	local handle = assert(getHandle(helmet), "O capacete não tem Handle")
	local offsets: Offsets = {}

	for _, child in helmet:GetChildren() do
		if child ~= handle and child:IsA("BasePart") then
			offsets[child] = handle.CFrame:ToObjectSpace(child.CFrame)
		end
	end

	return offsets
end

local function removeJoints(helmet: Accessory)
	for _, descendant in helmet:GetDescendants() do
		if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		end
	end
end

-- A morte do Humanoid desfaz as juntas, e a AccessoryWeld é do personagem anterior. Welds, ao
-- contrário de WeldConstraints, guardam a posição mesmo com o capacete fora do Workspace
local function rebuildJoints(helmet: Accessory)
	removeJoints(helmet)

	local handle = assert(getHandle(helmet), "O capacete não tem Handle")
	handle.Anchored = false

	for part, offset in offsetsByHelmet[helmet] do
		local weld = Instance.new("Weld")
		weld.Part0 = handle
		weld.Part1 = part
		weld.C0 = offset
		weld.Parent = part
		part.Anchored = false
	end
end

local function createPool(size: number): ObjectPoolModule.ObjectPool<Accessory>
	local models = ReplicatedStorage.Shared:WaitForChild("Models")
	local template = models:WaitForChild(HelmetConfig.TemplateName) :: Accessory

	return ObjectPoolModule.new({
		Create = function(): Accessory
			local helmet = template:Clone()
			helmet:AddTag(HelmetConfig.Tag)
			offsetsByHelmet[helmet] = readOffsets(helmet)

			return helmet
		end,
		-- Quem veste é que põe o capacete no personagem
		OnAcquire = function(_helmet: Accessory) end,
		OnRelease = function(helmet: Accessory)
			helmet.Parent = nil
			rebuildJoints(helmet)
		end,
		InitialSize = size,
		BatchSize = HelmetConfig.PoolBatchSize,
	})
end

function HelmetPool.init(dummyCount: number)
	pool = createPool(TeamConfig.MaxPlayersPerTeam * #TeamConfig.Teams + dummyCount)
end

function HelmetPool.acquire(color: Color3): Accessory
	assert(pool, "HelmetPool.init não foi chamado")

	local helmet = pool:Acquire()
	local coloredPart = helmet:FindFirstChild(HelmetConfig.TeamColoredPartName) :: BasePart
	coloredPart.Color = color

	return helmet
end

function HelmetPool.release(helmet: Accessory)
	assert(pool, "HelmetPool.init não foi chamado")

	if not isComplete(helmet) then
		offsetsByHelmet[helmet] = nil
		helmet:Destroy()
		return
	end

	-- Devolver duas vezes entregaria o mesmo capacete a dois personagens
	if not helmet.Parent then
		return
	end

	pool:Release(helmet)
end

return table.freeze(HelmetPool)
