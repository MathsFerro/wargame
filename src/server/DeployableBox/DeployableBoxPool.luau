--!strict
-- Caixas reaproveitadas, um pool por tipo. As paradas ficam só em memória (sem Parent); as em
-- uso, na pasta do tipo no Workspace.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

-- A config de cada tipo de caixa serve como Kind
export type Kind = {
	read Tag: string,
	read FolderName: string,
	read ModelName: string,
}

local DeployableBoxPool = {}

function DeployableBoxPool.new(kind: Kind): ObjectPoolModule.ObjectPool<Model>
	local template = ReplicatedStorage.Shared.Models:FindFirstChild(kind.ModelName)
	assert(template and template:IsA("Model"), `modelo "{kind.ModelName}" não encontrado`)

	local folder = Instance.new("Folder")
	folder.Name = kind.FolderName
	folder.Parent = Workspace

	return ObjectPoolModule.new({
		Create = function(): Model
			local box = template:Clone()
			-- A origem das peças é o centro da base, para a caixa assentar no chão
			box.WorldPivot = CFrame.identity
			box:AddTag(DeployableBoxConfig.Tag)
			box:AddTag(kind.Tag)
			-- Com StreamingEnabled, a caixa chega inteira a todos, a qualquer distância
			box.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

			return box
		end,
		OnAcquire = function(box: Model)
			box.Parent = folder
		end,
		OnRelease = function(box: Model)
			box.Parent = nil
		end,
		InitialSize = DeployableBoxConfig.PoolSize,
	})
end

return table.freeze(DeployableBoxPool)
