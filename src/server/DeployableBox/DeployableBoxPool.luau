--!strict
-- Caixas reaproveitadas, um pool por tipo. As paradas ficam só em memória (sem Parent); as em
-- uso, na pasta do tipo no Workspace.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local ItemMeshModule = require(ReplicatedStorage.Shared.Modules.ItemMeshModule)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

-- A config de cada tipo de caixa serve como Kind
export type Kind = {
	read Tag: string,
	read FolderName: string,
	read ModelName: string,
}

local BODY_NAME = "Body" -- a peça que os raios acertam e em que a interface se prende

local DeployableBoxPool = {}

-- A caixa é uma malha só, com a origem no centro da base, para assentar no chão
local function createBox(kind: Kind): Model
	local spec = ItemMeshModule.spec(`{kind.ModelName}/{BODY_NAME}`)
	local body = ItemMeshModule.create(spec)
	body.CFrame = spec.Offset
	body.Anchored = true
	-- Tiros, golpes e a construção precisam achar a caixa
	body.CanQuery = true

	local box = Instance.new("Model")
	box.Name = kind.ModelName
	body.Parent = box
	box.WorldPivot = CFrame.identity

	return box
end

function DeployableBoxPool.new(kind: Kind): ObjectPoolModule.ObjectPool<Model>
	local folder = Instance.new("Folder")
	folder.Name = kind.FolderName
	folder.Parent = Workspace

	return ObjectPoolModule.new({
		Create = function(): Model
			local box = createBox(kind)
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
