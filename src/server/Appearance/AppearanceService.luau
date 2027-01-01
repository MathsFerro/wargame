--!strict
-- Veste o uniforme e tira do avatar o que não combina com ele: os CharacterMesh mudam o formato do
-- corpo R6, e os acessórios, menos os de rosto, atrapalhariam o equipamento. Cor de pele e rosto
-- ficam.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local UniformConfig = require(ReplicatedStorage.Shared.UniformConfig)
local VipService = require(script.Parent.Parent.Vip.VipService)

local appearanceConnections: { [Player]: RBXScriptConnection } = {}
local characterConnections: { [Player]: RBXScriptConnection } = {}

local AppearanceService = {}

local function isFaceAccessory(accessory: Instance): boolean
	if accessory:IsA("Accessory") and accessory.AccessoryType ~= Enum.AccessoryType.Unknown then
		return UniformConfig.KeptAccessoryTypes[accessory.AccessoryType] == true
	end

	local handle = accessory:FindFirstChild("Handle")
	if not handle then
		return false
	end

	for _, attachmentName in UniformConfig.KeptAttachmentNames do
		if handle:FindFirstChild(attachmentName) then
			return true
		end
	end

	return false
end

local function isUnwanted(instance: Instance): boolean
	-- O equipamento e o uniforme do jogo também são acessórios e roupas
	if instance:HasTag(GearConfig.Tag) then
		return false
	end
	if instance:IsA("Accoutrement") then
		return not isFaceAccessory(instance)
	end
	-- A T-shirt fica por cima da camisa e cobriria o uniforme
	if instance:IsA("Shirt") or instance:IsA("ShirtGraphic") then
		return UniformConfig.ShirtTemplateId ~= ""
	end
	if instance:IsA("Pants") then
		return UniformConfig.PantsTemplateId ~= ""
	end

	return instance:IsA("CharacterMesh")
end

-- Adiado porque não se pode tirar do pai uma instância que ainda está entrando nele
local function removeUnwanted(instance: Instance)
	if isUnwanted(instance) then
		task.defer(instance.Destroy, instance)
	end
end

local function wear(character: Model, clothing: Clothing)
	clothing:AddTag(GearConfig.Tag)
	clothing.Parent = character
end

-- Sem o ID da peça VIP, vale a comum
local function getTemplate(commonId: string, vipId: string, isVip: boolean?): string
	return if isVip and vipId ~= "" then vipId else commonId
end

-- Também para os bonecos de teste e os bots, sem "isVip"
function AppearanceService.dress(character: Model, isVip: boolean?)
	-- O modelo pode já vir com roupa, até vazia, e ficaria com duas
	for _, child in character:GetChildren() do
		removeUnwanted(child)
	end

	local shirtId =
		getTemplate(UniformConfig.ShirtTemplateId, UniformConfig.VipShirtTemplateId, isVip)
	if shirtId ~= "" then
		local shirt = Instance.new("Shirt")
		shirt.ShirtTemplate = shirtId
		wear(character, shirt)
	end
	local pantsId =
		getTemplate(UniformConfig.PantsTemplateId, UniformConfig.VipPantsTemplateId, isVip)
	if pantsId ~= "" then
		local pants = Instance.new("Pants")
		pants.PantsTemplate = pantsId
		wear(character, pants)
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
	AppearanceService.dress(character, VipService.isVipCharacter(player, character))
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

local function warnMissingTemplates()
	if UniformConfig.ShirtTemplateId == "" then
		warn("[Appearance] ShirtTemplateId vazio em UniformConfig: a camisa do avatar fica")
	end
	if UniformConfig.PantsTemplateId == "" then
		warn("[Appearance] PantsTemplateId vazio em UniformConfig: a calça do avatar fica")
	end
end

function AppearanceService.init()
	warnMissingTemplates()

	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(AppearanceService)
