--!strict
-- Regra dos gadgets: cria a Tool de cada nascimento, valida os usos e guarda as recargas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local GadgetBehavior = require(script.Parent.GadgetBehavior)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local GadgetToolFactory = require(script.Parent.GadgetToolFactory)

export type Response = { Success: boolean, Message: string }
export type CooldownObserver = (
	player: Player,
	gadgetId: string,
	remaining: number,
	duration: number
) -> ()
export type UseObserver = (player: Player) -> ()

local MINIMUM_DRAW_AGE = GadgetConfig.DrawDuration - GadgetConfig.Server.DrawTolerance

local templates: { [string]: Tool } = {}
local behaviors: { [string]: GadgetBehavior.Behavior } = {}
-- Fim de cada recarga, em os.clock(). Por UserId, para sobreviver à morte e à reconexão
local cooldownEnds: { [number]: { [string]: number } } = {}
local cooldownObserver: CooldownObserver? = nil
local useObservers: { UseObserver } = {}

local GadgetService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

local function getRemaining(userId: number, gadgetId: string): number
	local ends = cooldownEnds[userId]
	local endTime = if ends then ends[gadgetId] else nil

	return if endTime then math.max(0, endTime - os.clock()) else 0
end

local function notifyCooldown(player: Player, gadgetId: string, duration: number)
	if cooldownObserver then
		local remaining = getRemaining(player.UserId, gadgetId)
		cooldownObserver(player, gadgetId, remaining, duration)
	end
end

-- Guardada, a ferramenta fica na mochila; na mão, no personagem
local function setToolVisible(player: Player, gadgetId: string, isVisible: boolean)
	local containers: { Instance? } = { player.Character, player:FindFirstChildOfClass("Backpack") }
	for _, container in containers do
		local tool = container:FindFirstChild(gadgetId)
		if tool then
			GadgetToolFactory.setVisible(tool, isVisible)
		end
	end
end

-- Confere a recarga antes de mostrar o item. Se ainda faltar algo, espera o resto, para ele não
-- ficar escondido
local function showWhenReady(userId: number, gadgetId: string)
	local remaining = getRemaining(userId, gadgetId)
	if remaining > 0 then
		task.delay(remaining, showWhenReady, userId, gadgetId)
		return
	end

	-- O jogador pode ter saído e voltado durante a recarga
	local player = Players:GetPlayerByUserId(userId)
	if player then
		setToolVisible(player, gadgetId, true)
	end
end

local function startCooldown(player: Player, gadgetId: string, duration: number)
	local userId = player.UserId
	local ends = cooldownEnds[userId] or {}
	cooldownEnds[userId] = ends
	ends[gadgetId] = os.clock() + duration

	setToolVisible(player, gadgetId, false)
	notifyCooldown(player, gadgetId, duration)

	task.delay(duration, showWhenReady, userId, gadgetId)
end

-- Só as recargas ainda em andamento precisam ser guardadas de quem saiu
local function pruneCooldowns()
	local now = os.clock()
	for userId, ends in cooldownEnds do
		for gadgetId, endTime in ends do
			if endTime <= now then
				ends[gadgetId] = nil
			end
		end
		if not next(ends) then
			cooldownEnds[userId] = nil
		end
	end
end

local function findHeldGadget(character: Model): GadgetConfig.Gadget?
	local tool = character:FindFirstChildOfClass("Tool")
	if not tool or CharacterModule.hasSeveralTools(character) then
		return nil
	end

	return GadgetConfig.Gadgets[tool.Name]
end

-- Gadget sem comportamento ou sem visual para o servidor aqui, e não no meio de um nascimento
function GadgetService.init()
	for gadgetId, gadget in GadgetConfig.Gadgets do
		templates[gadgetId] = GadgetToolFactory.create(gadgetId)
		if gadget.Cooldown then
			local module = script.Parent.Behaviors:FindFirstChild(gadgetId)
			assert(module and module:IsA("ModuleScript"), `gadget "{gadgetId}" sem comportamento`)
			behaviors[gadgetId] = (require :: any)(module)
		end
	end

	Players.PlayerRemoving:Connect(pruneCooldowns)
end

-- A Tool de um nascimento, já escondida se a recarga estiver em andamento
function GadgetService.createTool(player: Player, gadgetId: string): Tool
	local tool = templates[gadgetId]:Clone()
	GadgetToolFactory.setVisible(tool, getRemaining(player.UserId, gadgetId) <= 0)
	local duration = GadgetConfig.Gadgets[gadgetId].Cooldown
	if duration then
		notifyCooldown(player, gadgetId, duration)
	end

	return tool
end

function GadgetService.isRecharging(player: Player, gadgetId: string): boolean
	return getRemaining(player.UserId, gadgetId) > 0
end

function GadgetService.observeCooldown(observer: CooldownObserver)
	cooldownObserver = observer
end

-- Avisa cada uso aceito
function GadgetService.observeUse(observer: UseObserver)
	table.insert(useObservers, observer)
end

-- Zera as recargas de todos, inclusive de quem saiu, e avisa quem está no servidor
function GadgetService.resetCooldowns()
	local previousEnds = table.clone(cooldownEnds)
	table.clear(cooldownEnds)

	for userId, ends in previousEnds do
		local player = Players:GetPlayerByUserId(userId)
		if not player then
			continue
		end
		for gadgetId in ends do
			-- Sem tempo restante, a duração não é usada
			notifyCooldown(player, gadgetId, 0)
		end
	end
end

-- direction já chega com tipo e valor validados pelo controller.
-- Nada aqui pode pausar a thread: a recarga é conferida e iniciada de uma vez
function GadgetService.use(player: Player, direction: Vector3): Response
	local character, head = CharacterModule.findAlive(player)
	local gadget = if character then findHeldGadget(character) else nil
	if not character or not head or not gadget or not gadget.Cooldown then
		return reject("You can't use a gadget right now")
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return reject("Still drawing your gadget")
	end

	if getRemaining(player.UserId, gadget.Id) > 0 then
		return reject("Still recharging")
	end

	startCooldown(player, gadget.Id, gadget.Cooldown)
	behaviors[gadget.Id].use({
		player = player,
		character = character,
		head = head,
		direction = direction,
	})
	for _, observer in useObservers do
		observer(player)
	end

	return { Success = true, Message = "Gadget used" }
end

return table.freeze(GadgetService)
