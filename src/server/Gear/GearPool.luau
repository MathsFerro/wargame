--!strict
-- Capacetes, mochilas e faixas reaproveitados, parados só em memória (sem Parent). Há um pool
-- por tipo de peça.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

-- Onde cada parte fica em relação ao Handle
type Offsets = { [BasePart]: CFrame }
type Record = {
	offsets: Offsets,
	piece: GearConfig.Piece,
}

local records: { [Accessory]: Record } = {}
local pools: { [GearConfig.Piece]: ObjectPoolModule.ObjectPool<Accessory> } = {}

local GearPool = {}

local function getHandle(accessory: Accessory): BasePart?
	local handle = accessory:FindFirstChild("Handle")

	return if handle and handle:IsA("BasePart") then handle else nil
end

-- A queda do mapa ou a destruição do corpo podem levar a peça inteira ou só algumas partes
local function isComplete(accessory: Accessory): boolean
	local record = records[accessory]
	if not record or not getHandle(accessory) then
		return false
	end

	for part in record.offsets do
		if part.Parent ~= accessory then
			return false
		end
	end

	return true
end

local function readOffsets(accessory: Accessory): Offsets
	local handle = assert(getHandle(accessory), `{accessory.Name} não tem Handle`)
	local offsets: Offsets = {}

	for _, child in accessory:GetChildren() do
		if child ~= handle and child:IsA("BasePart") then
			offsets[child] = handle.CFrame:ToObjectSpace(child.CFrame)
		end
	end

	return offsets
end

local function removeJoints(accessory: Accessory)
	for _, descendant in accessory:GetDescendants() do
		if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		end
	end
end

-- A morte do Humanoid desfaz as juntas, e a AccessoryWeld é do personagem anterior. Welds, ao
-- contrário de WeldConstraints, guardam a posição mesmo com a peça fora do Workspace
local function rebuildJoints(accessory: Accessory)
	removeJoints(accessory)

	local handle = assert(getHandle(accessory), `{accessory.Name} não tem Handle`)
	handle.Anchored = false

	for part, offset in records[accessory].offsets do
		local weld = Instance.new("Weld")
		weld.Part0 = handle
		weld.Part1 = part
		weld.C0 = offset
		weld.Parent = part
		part.Anchored = false
	end
end

local function createPool(
	piece: GearConfig.Piece,
	size: number
): ObjectPoolModule.ObjectPool<Accessory>
	local models = ReplicatedStorage.Shared:WaitForChild("Models")
	local template = models:WaitForChild(piece.TemplateName) :: Accessory

	return ObjectPoolModule.new({
		Create = function(): Accessory
			local accessory = template:Clone()
			accessory:AddTag(GearConfig.Tag)
			records[accessory] = {
				offsets = readOffsets(accessory),
				piece = piece,
			}

			return accessory
		end,
		-- Quem veste é que põe a peça no personagem
		OnAcquire = function(_accessory: Accessory) end,
		OnRelease = function(accessory: Accessory)
			accessory.Parent = nil
			rebuildJoints(accessory)
		end,
		InitialSize = size,
		BatchSize = GearConfig.PoolBatchSize,
	})
end

function GearPool.init(dummyCount: number)
	local size = TeamConfig.MaxPlayersPerTeam * #TeamConfig.Teams + dummyCount
	for _, piece in GearConfig.Pieces do
		pools[piece] = createPool(piece, size)
	end
end

-- Uma peça de cada tipo, já na cor do time
function GearPool.acquireKit(color: Color3): { Accessory }
	assert(next(pools), "GearPool.init não foi chamado")

	local kit = {}
	for _, piece in GearConfig.Pieces do
		local accessory = pools[piece]:Acquire()
		for _, partName in piece.TeamColoredPartNames do
			local part = accessory:FindFirstChild(partName) :: BasePart
			part.Color = color
		end
		table.insert(kit, accessory)
	end

	return kit
end

function GearPool.release(accessory: Accessory)
	local record = records[accessory]
	if not record or not isComplete(accessory) then
		records[accessory] = nil
		accessory:Destroy()
		return
	end

	-- Devolver duas vezes entregaria a mesma peça a dois personagens
	if not accessory.Parent then
		return
	end

	-- Lido aqui, e não no Create: o aquecimento cria antes de o pool entrar em "pools"
	pools[record.piece]:Release(accessory)
end

return table.freeze(GearPool)
