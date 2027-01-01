--!strict
-- Regra do selo de novidades: compara a versão do jogo com a última que o jogador viu e avisa o
-- client por um atributo do Player. Sem sessão de dados, não há atributo nem gravação.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)
local VersionModule = require(ReplicatedStorage.Shared.Modules.VersionModule)

local CURRENT_VERSION = UpdatesConfig.CurrentVersion

export type Response = { Success: boolean, Message: string }

local UpdatesService = {}

local function setUnseen(player: Player, isUnseen: boolean)
	player:SetAttribute(UpdatesConfig.UnseenAttribute, if isUnseen then true else nil)
end

local function onSessionChanged(userId: number)
	local player = Players:GetPlayerByUserId(userId)
	if not player then
		return
	end

	local lastSeen = DataService.getLastSeenUpdate(userId)
	if not lastSeen then
		setUnseen(player, false)
		return
	end

	-- Jogador novo, registro antigo ou valor ilegível: o selo só vale a partir da próxima versão
	if not VersionModule.isValid(lastSeen) then
		DataService.setLastSeenUpdate(userId, CURRENT_VERSION)
		setUnseen(player, false)
		return
	end

	setUnseen(player, VersionModule.isNewer(CURRENT_VERSION, lastSeen))
end

-- O jogador abriu a aba. A versão salva nunca diminui: um server antigo não desfaz o que um novo gravou
function UpdatesService.markSeen(player: Player): Response
	local lastSeen = DataService.getLastSeenUpdate(player.UserId)
	if not lastSeen then
		return { Success = false, Message = "Updates unavailable" }
	end

	if VersionModule.isNewer(CURRENT_VERSION, lastSeen) then
		DataService.setLastSeenUpdate(player.UserId, CURRENT_VERSION)
	end
	setUnseen(player, false)

	return { Success = true, Message = "Update seen" }
end

local function hasLines(version: UpdatesConfig.Version): boolean
	for _, section in version.Sections do
		if #section.Lines > 0 then
			return true
		end
	end

	return false
end

-- Só avisa: fora do topo, um erro na lista não afeta o selo
local function checkVersions()
	local newerNumber: string? = nil
	for index, version in UpdatesConfig.Versions do
		local number = version.Number
		if not hasLines(version) then
			warn(`[Updates] versão sem linhas no UpdatesConfig: "{number}" (posição {index})`)
		end
		if not VersionModule.isValid(number) then
			warn(`[Updates] versão inválida no UpdatesConfig: "{number}" (posição {index})`)
			continue
		end

		if newerNumber and not VersionModule.isNewer(newerNumber, number) then
			warn(`[Updates] UpdatesConfig fora de ordem: {newerNumber} está acima de {number}`)
		end
		newerNumber = number
	end
end

function UpdatesService.init()
	checkVersions()
	if not VersionModule.isValid(CURRENT_VERSION) then
		warn("[Updates] sem uma versão válida no topo, o selo fica desligado")
		return
	end

	DataService.observeSession(onSessionChanged)
end

return table.freeze(UpdatesService)
