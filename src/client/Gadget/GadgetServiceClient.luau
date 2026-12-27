--!strict
-- Comunicação dos gadgets com o server e a cópia das recargas em andamento.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local useGadget = events:WaitForChild("UseGadget") :: RemoteEvent
local gadgetCooldownChanged = events:WaitForChild("GadgetCooldownChanged") :: RemoteEvent

-- startedAt em os.clock()
export type Cooldown = { startedAt: number, duration: number }
type Listener = (gadgetId: string, cooldown: Cooldown?) -> ()

local cooldowns: { [string]: Cooldown } = {}
local expiryThreads: { [string]: thread } = {}
local listeners: { Listener } = {}

local function setCooldown(gadgetId: string, cooldown: Cooldown?)
	cooldowns[gadgetId] = cooldown
	for _, listener in listeners do
		task.spawn(listener, gadgetId, cooldown)
	end
end

local function onCooldownChanged(gadgetId: string, remaining: number, duration: number)
	local expiryThread = expiryThreads[gadgetId]
	if expiryThread then
		expiryThreads[gadgetId] = nil
		task.cancel(expiryThread)
	end

	if remaining <= 0 then
		setCooldown(gadgetId, nil)
		return
	end

	setCooldown(gadgetId, { startedAt = os.clock() - (duration - remaining), duration = duration })
	expiryThreads[gadgetId] = task.delay(remaining, function()
		expiryThreads[gadgetId] = nil
		setCooldown(gadgetId, nil)
	end)
end

-- Uma só conexão, com o estado guardado: quem ouve depois não perde a recarga em andamento
gadgetCooldownChanged.OnClientEvent:Connect(onCooldownChanged)

local GadgetServiceClient = {}

function GadgetServiceClient.use(direction: Vector3)
	useGadget:FireServer(direction)
end

function GadgetServiceClient.getCooldown(gadgetId: string): Cooldown?
	return cooldowns[gadgetId]
end

-- cooldown nil quando a recarga termina
function GadgetServiceClient.onCooldownChanged(callback: Listener)
	table.insert(listeners, callback)
	for gadgetId, cooldown in cooldowns do
		task.spawn(callback, gadgetId, cooldown)
	end
end

return table.freeze(GadgetServiceClient)
