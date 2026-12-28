--!strict
-- Os modelos das armas no chão, um pool por arma primária, com as mesmas peças da arma na mão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local ViewModelBuilder = require(script.Parent.Parent.ViewModel.ViewModelBuilder)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local pools: { [string]: ObjectPoolModule.ObjectPool<Model> } = {}
local modelParts: { [Model]: { BasePart } } = {}
local modelLifts: { [Model]: number } = {} -- do pivô até o chão, com a arma deitada

local folder = Instance.new("Folder")
folder.Name = "DroppedWeaponModels"
folder.Parent = workspace

local DroppedWeaponModels = {}

local function isShownOnGround(spec: ViewModelConfig.PartSpec): boolean
	if spec.IsViewModelOnly then
		return false
	end

	for _, prefix in DroppedWeaponConfig.OmittedPartPrefixes do
		if string.sub(spec.Name, 1, #prefix) == prefix then
			return false
		end
	end

	return true
end

-- buildParts já as deixa ancoradas, sem colisão, sombra nem raios. O pivô vai para o meio da arma
local function createModel(item: ViewModelConfig.Item): Model
	local groundItem = table.clone(item)
	groundItem.Parts = {}
	for _, spec in item.Parts do
		if isShownOnGround(spec) then
			table.insert(groundItem.Parts, spec)
		end
	end

	local model = ViewModelBuilder.buildParts(groundItem)
	model.WorldPivot = CFrame.identity
	local center, size = model:GetBoundingBox()
	modelLifts[model] = size.X / 2
	model.WorldPivot = CFrame.new(center.Position)
	-- O modelo volta ao pool sem ser destruído, e a lista vale enquanto ele existir
	modelParts[model] = model:GetChildren() :: { BasePart }

	return model
end

local function setTransparency(model: Model, transparency: number)
	for _, part in modelParts[model] do
		-- Soma à transparência da peça, sem precisar guardar a original
		part.LocalTransparencyModifier = transparency
	end
end

DroppedWeaponModels.setTransparency = setTransparency

function DroppedWeaponModels.acquire(weaponId: string): Model
	return pools[weaponId]:Acquire()
end

function DroppedWeaponModels.release(weaponId: string, model: Model)
	pools[weaponId]:Release(model)
end

-- cframe é o chão, e progress vai de 0 a 1: ela sai de height acima, já deitada de lado, e cai
-- em linha reta
function DroppedWeaponModels.pose(model: Model, cframe: CFrame, height: number, progress: number)
	local drop = height * (1 - progress * progress)

	model:PivotTo(
		cframe * CFrame.new(0, modelLifts[model] + drop, 0) * CFrame.Angles(0, 0, math.pi / 2)
	)
end

for weaponId, weapon in WeaponConfig.Weapons do
	local item = ViewModelConfig.Items[weaponId]
	if weapon.Slot ~= "Primary" or not item then
		continue
	end

	pools[weaponId] = ObjectPoolModule.new({
		Create = function(): Model
			return createModel(item)
		end,
		OnAcquire = function(model: Model)
			model.Parent = folder
		end,
		OnRelease = function(model: Model)
			setTransparency(model, 0)
			model.Parent = nil
		end,
		InitialSize = DroppedWeaponConfig.ClientPoolSize,
	})
end

return table.freeze(DroppedWeaponModels)
