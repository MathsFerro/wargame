--!strict
-- As nuvens de fumaça abertas. Cada uma é um objeto replicado com atributos, para quem entra
-- depois também ver; some ao fim do tempo ou quando passa do teto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SmokeConfig = require(ReplicatedStorage.Shared.SmokeConfig)

local folder = Instance.new("Folder")
folder.Name = SmokeConfig.FolderName

local clouds: { Instance } = {} -- da mais antiga para a mais nova

local SmokeCloudService = {}

local function remove(cloud: Instance)
	local index = table.find(clouds, cloud)
	if not index then
		return
	end

	table.remove(clouds, index)
	cloud:Destroy()
end

function SmokeCloudService.init()
	folder.Parent = ReplicatedStorage
end

-- Nada aqui pode pausar a thread
function SmokeCloudService.open(teamName: string, position: Vector3)
	if #clouds >= SmokeConfig.MaxClouds then
		remove(clouds[1])
	end

	local cloud = Instance.new("Configuration")
	cloud.Name = "SmokeCloud"
	cloud:SetAttribute(SmokeConfig.PositionAttribute, position)
	cloud:SetAttribute(SmokeConfig.TeamAttribute, teamName)
	cloud:SetAttribute(
		SmokeConfig.EndsAtAttribute,
		Workspace:GetServerTimeNow() + SmokeConfig.Duration
	)
	-- Por último, para chegar ao client já com os atributos
	cloud.Parent = folder
	table.insert(clouds, cloud)

	task.delay(SmokeConfig.Duration, remove, cloud)
end

function SmokeCloudService.clear()
	while clouds[1] do
		remove(clouds[1])
	end
end

return table.freeze(SmokeCloudService)
