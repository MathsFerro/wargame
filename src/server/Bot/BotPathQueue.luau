--!strict
-- Fila única dos cálculos de caminho: limita quantos começam por segundo, quantos correm juntos e a
-- frequência de cada bot.

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotTerrainCosts = require(script.Parent.BotTerrainCosts)

local LIMITS = BotNavigationConfig.Paths
local AGENT = BotNavigationConfig.Agent
local START_INTERVAL = 1 / LIMITS.MaxPerSecond

export type Request = {
	botId: number,
	teamName: string,
	from: Vector3,
	to: Vector3,
	canJump: boolean,
}

-- nil sem caminho. Quem recebe o Path o destrói
export type Callback = (path: Path?) -> ()

export type Ticket = {
	request: Request,
	callback: Callback,
	isCancelled: boolean,
}

local pending: { Ticket } = {}
local activeCount = 0
local nextStartTime = 0
-- Pelo id da vaga, que vale entre uma vida e outra e é reaproveitado
local lastStartTimes: { [number]: number } = {}
local pumpThread: thread? = nil

local BotPathQueue = {}

local function compute(request: Request): Path?
	local costs = BotTerrainCosts.get(request.teamName)
	-- Um erro aqui dentro não pode subir: a vaga da fila nunca seria devolvida
	local isCreated, created = pcall(function(): Path
		return PathfindingService:CreatePath({
			AgentRadius = AGENT.Radius,
			AgentHeight = AGENT.Height,
			AgentCanJump = request.canJump,
			AgentCanClimb = false,
			Costs = costs,
		})
	end)
	if not isCreated then
		warn(`[Bot] falha ao criar um caminho: {created}`)
		return nil
	end

	local path = created :: Path
	local isComputed, message = pcall(function()
		path:ComputeAsync(request.from, request.to)
	end)
	if not isComputed then
		warn(`[Bot] falha ao calcular um caminho: {message}`)
	end
	if isComputed and path.Status == Enum.PathStatus.Success then
		return path
	end

	path:Destroy()

	return nil
end

-- O primeiro da fila que já pode começar ou, sem nenhum, quanto falta para o próximo
local function takeNext(now: number): (Ticket?, number?)
	if #pending == 0 then
		return nil, nil
	end
	if now < nextStartTime then
		return nil, nextStartTime - now
	end

	local shortestWait = math.huge
	for index, ticket in pending do
		local lastStartTime = lastStartTimes[ticket.request.botId] or -math.huge
		local wait = lastStartTime + LIMITS.BotInterval - now
		if wait <= 0 then
			table.remove(pending, index)
			return ticket, nil
		end
		shortestWait = math.min(shortestWait, wait)
	end

	return nil, shortestWait
end

local pump: () -> ()

local function run(ticket: Ticket)
	-- Pode ter sido cancelado entre a saída da fila e aqui
	local path = if ticket.isCancelled then nil else compute(ticket.request)
	activeCount -= 1
	-- Antes de entregar, para um erro em quem recebe não parar a fila
	pump()

	-- O cálculo pausou a thread: a vida, o mapa ou o pedido podem ter acabado
	if not ticket.isCancelled then
		ticket.callback(path)
	elseif path then
		path:Destroy()
	end
end

function pump()
	if pumpThread then
		task.cancel(pumpThread)
		pumpThread = nil
	end

	while activeCount < LIMITS.MaxConcurrent do
		local now = os.clock()
		local ticket, wait = takeNext(now)
		if ticket then
			activeCount += 1
			nextStartTime = now + START_INTERVAL
			lastStartTimes[ticket.request.botId] = now
			-- Adiado: um cálculo que falha sem pausar entregaria antes de request retornar o Ticket
			task.defer(run, ticket)
			continue
		end

		if wait then
			pumpThread = task.delay(wait, function()
				-- Liberada antes, para a fila não cancelar a própria thread
				pumpThread = nil
				pump()
			end)
		end
		return
	end
end

-- O callback sempre roda depois de request retornar, e nunca se o pedido for cancelado
function BotPathQueue.request(request: Request, callback: Callback): Ticket
	local ticket: Ticket = { request = request, callback = callback, isCancelled = false }
	table.insert(pending, ticket)
	pump()

	return ticket
end

function BotPathQueue.cancel(ticket: Ticket)
	ticket.isCancelled = true
	local index = table.find(pending, ticket)
	if index then
		table.remove(pending, index)
	end
end

return table.freeze(BotPathQueue)
