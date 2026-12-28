--!strict
-- Entrada dos Remotes do loadout: valida os argumentos, limita a frequência e delega.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutService = require(script.Parent.LoadoutService)
local TeamService = require(script.Parent.Parent.Team.TeamService)

type RequestTimes = { [Player]: number }

local events = ReplicatedStorage:WaitForChild("Events")
local deploy = events:WaitForChild("Deploy") :: RemoteFunction
local saveLoadout = events:WaitForChild("SaveLoadout") :: RemoteFunction
local editLoadout = events:WaitForChild("EditLoadout") :: RemoteEvent

local lastDeployTimes: RequestTimes = {}
local lastEditTimes: RequestTimes = {}
local lastSaveTimes: RequestTimes = {}

local function isAllowedNow(lastTimes: RequestTimes, player: Player): boolean
	local now = os.clock()
	local lastTime = lastTimes[player]
	if lastTime and now - lastTime < LoadoutConfig.RequestCooldown then
		return false
	end

	lastTimes[player] = now

	return true
end

deploy.OnServerInvoke = function(
	player: Player,
	primary: unknown,
	secondary: unknown,
	gadget: unknown,
	throwable: unknown
): LoadoutService.Response
	if not isAllowedNow(lastDeployTimes, player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	if
		typeof(primary) ~= "string"
		or typeof(secondary) ~= "string"
		or typeof(gadget) ~= "string"
		or typeof(throwable) ~= "string"
	then
		return { Success = false, Message = "Invalid loadout" }
	end

	-- Um pedido recusado não pode trocar a escolha usada no respawn automático
	local check = TeamService.checkDeploy(player)
	if not check.Success then
		return check
	end

	local choice = LoadoutService.choose(player, {
		Primary = primary,
		Secondary = secondary,
		Gadget = gadget,
		Throwable = throwable,
	})
	if not choice.Success then
		return choice
	end

	return TeamService.deploy(player)
end

-- Sem nascer: a escolha só vale no próximo nascimento, então pode ser salva a qualquer momento
saveLoadout.OnServerInvoke = function(
	player: Player,
	primary: unknown,
	secondary: unknown,
	gadget: unknown,
	throwable: unknown
): LoadoutService.Response
	if not isAllowedNow(lastSaveTimes, player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	if
		typeof(primary) ~= "string"
		or typeof(secondary) ~= "string"
		or typeof(gadget) ~= "string"
		or typeof(throwable) ~= "string"
	then
		return { Success = false, Message = "Invalid loadout" }
	end

	return LoadoutService.choose(player, {
		Primary = primary,
		Secondary = secondary,
		Gadget = gadget,
		Throwable = throwable,
	})
end

editLoadout.OnServerEvent:Connect(function(player: Player)
	if isAllowedNow(lastEditTimes, player) then
		TeamService.holdRespawn(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastDeployTimes[player] = nil
	lastEditTimes[player] = nil
	lastSaveTimes[player] = nil
end)
