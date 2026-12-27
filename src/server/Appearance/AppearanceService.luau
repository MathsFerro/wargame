--!strict
-- Ajusta o avatar de quem nasce: os CharacterMesh mudam o formato do corpo R6, e chapéus e
-- cabelos atravessariam o capacete, então saem. Cor de pele, roupas e os demais acessórios ficam.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HelmetConfig = require(ReplicatedStorage.Shared.HelmetConfig)

local appearanceConnections: { [Player]: RBXScriptConnection } = {}
local characterConnections: { [Player]: RBXScriptConnection } = {}

local AppearanceService = {}

local function isAttachedToHead(accessory: Instance): boolean
	local handle = accessory:FindFirstChild("Handle")
	if not handle then
		return false
	end

	for _, attachmentName in HelmetConfig.RemovedAttachmentNames do
		if handle:FindFirstChild(attachmentName) then
			return true
		end
	end

	return false
end

local function isHatOrHair(instance: Instance): boolean
	-- O capacete do jogo também é do tipo Hat
	if not instance:IsA("Accoutrement") or instance:HasTag(HelmetConfig.Tag) then
		return false
	end

	if instance:IsA("Accessory") and instance.AccessoryType ~= Enum.AccessoryType.Unknown then
		return HelmetConfig.RemovedAccessoryTypes[instance.AccessoryType] == true
	end

	return isAttachedToHead(instance)
end

-- Adiado porque não se pode tirar do pai uma instância que ainda está entrando nele
local function removeUnwanted(instance: Instance)
	if instance:IsA("CharacterMesh") or isHatOrHair(instance) then
		task.defer(instance.Destroy, instance)
	end
end

local function stopWatchingCharacter(player: Player)
	local connection = appearanceConnections[player]
	if connection then
		connection:Disconnect()
		appearanceConnections[player] = nil
	end
end

local function watchCharacter(player: Player, character: Model)
	stopWatchingCharacter(player)

	-- A aparência pode terminar de carregar depois do CharacterAdded
	appearanceConnections[player] = character.ChildAdded:Connect(removeUnwanted)
	for _, child in character:GetChildren() do
		removeUnwanted(child)
	end
end

local function addPlayer(player: Player)
	if characterConnections[player] then
		return
	end

	characterConnections[player] = player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)

	if player.Character then
		watchCharacter(player, player.Character)
	end
end

local function removePlayer(player: Player)
	stopWatchingCharacter(player)

	local connection = characterConnections[player]
	if connection then
		connection:Disconnect()
		characterConnections[player] = nil
	end
end

function AppearanceService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(AppearanceService)
