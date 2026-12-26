--!strict
-- Comunicação das settings com o server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local getSettings = events:WaitForChild("GetSettings") :: RemoteFunction
local saveSettings = events:WaitForChild("SaveSettings") :: RemoteEvent

local pending: SettingsConfig.Settings = {}
local lastSendTime = -SettingsConfig.SendInterval
local isScheduled = false

local SettingsServiceClient = {}

local function send()
	isScheduled = false
	lastSendTime = os.clock()
	saveSettings:FireServer(table.clone(pending))
	table.clear(pending)
end

-- Ajustes seguidos são juntados e adiados, em vez de descartados pelo limite do server
function SettingsServiceClient.save(name: string, value: SettingsConfig.Value)
	pending[name] = value
	if isScheduled then
		return
	end

	isScheduled = true
	local remaining = SettingsConfig.SendInterval - (os.clock() - lastSendTime)
	task.delay(math.max(0, remaining), send)
end

-- Pausa a thread até o server responder. nil se não deu para carregar
function SettingsServiceClient.load(): SettingsConfig.Settings?
	local isOk, result = pcall(function()
		return getSettings:InvokeServer()
	end)

	if not isOk or not result.Success then
		warn(`[Settings] falha ao carregar: {if isOk then result.Message else result}`)
		return nil
	end

	return result.Settings
end

return table.freeze(SettingsServiceClient)
