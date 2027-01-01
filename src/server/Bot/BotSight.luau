--!strict
-- Fila única das consultas de visão de todos os bots, com um teto por frame. Cada consulta é um raio,
-- que pode ainda atravessar nuvens de fumaça.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local SightModule = require(script.Parent.Parent.Modules.SightModule)

local MAX_QUERIES = BotCombatConfig.Sight.MaxQueriesPerFrame
-- A cabeça só importa quando o tronco está tampado
local AIMED_PARTS = table.freeze({ "Torso", "Head" })

-- Procura, na ordem da lista, o primeiro personagem à vista
export type Look = {
	head: BasePart, -- de quem olha
	candidates: { Model },
	isUrgent: boolean, -- passa na frente das que não são
	-- Sem argumentos, ninguém está à vista
	onDone: (character: Model?, part: BasePart?) -> (),
}

type Job = { look: Look, candidateIndex: number, partIndex: number }

local urgentQueue: { Job } = {}
local regularQueue: { Job } = {}
local connection: RBXScriptConnection? = nil

local BotSight = {}

-- Uma consulta. Retorna se a procura acabou
local function advance(job: Job): boolean
	local look = job.look
	local character = look.candidates[job.candidateIndex]
	if not character then
		look.onDone()
		return true
	end

	local part = character:FindFirstChild(AIMED_PARTS[job.partIndex])
	if
		part
		and part:IsA("BasePart")
		and SightModule.isVisible(look.head.Position, part.Position)
	then
		look.onDone(character, part)
		return true
	end

	job.partIndex += 1
	if job.partIndex > #AIMED_PARTS then
		job.partIndex = 1
		job.candidateIndex += 1
	end

	return false
end

local function processQueue()
	debug.profilebegin("BotSight")
	for _ = 1, MAX_QUERIES do
		local queue = if #urgentQueue > 0 then urgentQueue else regularQueue
		local job = queue[1]
		if not job then
			break
		end

		-- Fora da fila antes do aviso, que pode pedir outra procura
		table.remove(queue, 1)
		if not advance(job) then
			table.insert(queue, 1, job)
		end
	end
	debug.profileend()

	if #urgentQueue == 0 and #regularQueue == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end

function BotSight.request(look: Look)
	local queue = if look.isUrgent then urgentQueue else regularQueue
	table.insert(queue, { look = look, candidateIndex = 1, partIndex = 1 })
	if not connection then
		connection = RunService.Heartbeat:Connect(processQueue)
	end
end

-- Desiste sem avisar. Uma procura já atendida é ignorada
function BotSight.cancel(look: Look)
	local queue = if look.isUrgent then urgentQueue else regularQueue
	for index, job in queue do
		if job.look == look then
			table.remove(queue, index)
			return
		end
	end
end

return table.freeze(BotSight)
