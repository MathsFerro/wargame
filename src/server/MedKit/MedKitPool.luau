--!strict
-- Caixas médicas reaproveitadas. As paradas ficam só em memória (sem Parent); as em uso,
-- na pasta do Workspace.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local MedKitPool = {}

local pool: ObjectPoolModule.ObjectPool<Model>? = nil

local function createPool(): ObjectPoolModule.ObjectPool<Model>
	local template = ReplicatedStorage.Shared.Models.MedKit

	local folder = Instance.new("Folder")
	folder.Name = MedKitConfig.FolderName
	folder.Parent = Workspace

	return ObjectPoolModule.new({
		Create = function(): Model
			local medKit = template:Clone()
			-- A origem das peças é o centro da base, para a caixa assentar no chão
			medKit.WorldPivot = CFrame.identity
			medKit:AddTag(MedKitConfig.Tag)
			-- Com StreamingEnabled, a caixa e a área chegam inteiras a todos, a qualquer distância
			medKit.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

			return medKit
		end,
		OnAcquire = function(medKit: Model)
			medKit.Parent = folder
		end,
		OnRelease = function(medKit: Model)
			medKit.Parent = nil
		end,
		InitialSize = MedKitConfig.PoolSize,
	})
end

function MedKitPool.init()
	pool = createPool()
end

-- O CFrame é o do centro da base da caixa
function MedKitPool.acquire(cframe: CFrame): Model
	assert(pool, "MedKitPool.init não foi chamado")

	local medKit = pool:Acquire()
	medKit:PivotTo(cframe)

	return medKit
end

function MedKitPool.release(medKit: Model)
	assert(pool, "MedKitPool.init não foi chamado")

	-- Devolver duas vezes entregaria a mesma caixa a dois jogadores
	if not medKit.Parent then
		return
	end

	pool:Release(medKit)
end

return table.freeze(MedKitPool)
