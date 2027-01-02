--!strict
-- Os mapas do jogo: sorteia o da primeira partida e troca o que está no Workspace. Só mexe nas
-- instâncias; quem monta algo sobre o mapa (terra, bandeiras) é avisado por quem chama.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)

local CONTENT_NAMES = { MapConfig.FolderName, BlockConfig.Mound.ModelName }

-- As cópias intactas de cada mapa completo, pelo id
local templates: { [string]: { Instance } } = {}
local currentId = MapConfig.PlaceMapId

local MapService = {}

local function findSource(mapId: string): Instance?
	if mapId == MapConfig.PlaceMapId then
		return Workspace
	end

	local folder = ServerStorage:FindFirstChild(MapConfig.StorageFolderName)

	return if folder then folder:FindFirstChild(mapId) else nil
end

-- nil se o mapa não existe ou está incompleto
local function copyContents(mapId: string): { Instance }?
	local source = findSource(mapId)
	if not source then
		return nil
	end

	local copies = {}
	for _, name in CONTENT_NAMES do
		local content = source:FindFirstChild(name)
		if not content then
			return nil
		end
		content:SetAttribute(MapConfig.MapIdAttribute, mapId)
		table.insert(copies, content:Clone())
	end

	return copies
end

-- Os ids dos mapas que podem ser carregados, na ordem do MapConfig
function MapService.getAvailable(): { string }
	local available = {}
	for _, map in MapConfig.Maps do
		if templates[map.Id] then
			table.insert(available, map.Id)
		end
	end

	return available
end

function MapService.getCurrent(): string
	return currentId
end

-- Retorna se o mapa foi trocado. Nada aqui pausa a thread: o jogo nunca fica sem chão
function MapService.load(mapId: string): boolean
	local template = templates[mapId]
	if mapId == currentId or not template then
		return false
	end

	for _, name in CONTENT_NAMES do
		local content = Workspace:FindFirstChild(name)
		if content then
			content:Destroy()
		end
	end
	for _, content in template do
		content:Clone().Parent = Workspace
	end
	currentId = mapId

	return true
end

local function pickFirst(available: { string }): string
	local studioMapId = if RunService:IsStudio() then MapConfig.StudioMapId else nil
	if studioMapId and table.find(available, studioMapId) then
		return studioMapId
	end

	return available[math.random(#available)]
end

-- Antes de qualquer service mexer no mapa do place, para a cópia dele sair intacta
function MapService.init()
	for _, map in MapConfig.Maps do
		templates[map.Id] = copyContents(map.Id)
		if not templates[map.Id] then
			warn(`[Map] o mapa {map.Id} não existe ou está incompleto`)
		end
	end

	local available = MapService.getAvailable()
	if #available > 0 then
		MapService.load(pickFirst(available))
	end
end

return table.freeze(MapService)
