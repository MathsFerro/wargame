--!strict
-- Caixa de Shields: solta a caixa com o estoque cheio e valida cada uso.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local LeanSpaceModule = require(ReplicatedStorage.Shared.Modules.LeanSpaceModule)
local ProgressionService = require(script.Parent.Parent.Progression.ProgressionService)
local ShieldBoxConfig = require(ReplicatedStorage.Shared.ShieldBoxConfig)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)
local ShieldService = require(script.Parent.Parent.Shield.ShieldService)

export type Response = { Success: boolean, Message: string }

local SHIELD_PER_USE = HealthConfig.Shield.MaxPoints / HealthConfig.Shield.Segments
local MAX_DISTANCE = ShieldBoxConfig.Prompt.MaxDistance + ShieldBoxConfig.Server.DistanceTolerance

local ShieldBoxService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

local function canReach(character: Model, head: BasePart, position: Vector3): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local promptPosition = position + Vector3.yAxis * ShieldBoxConfig.Prompt.Height
	if (root.Position - promptPosition).Magnitude > MAX_DISTANCE then
		return false
	end

	return LeanSpaceModule.isHeadClear(character, head)
		and DeployableBoxService.isVisible(head.Position, promptPosition)
end

-- direction já chega validada. Nada aqui pode pausar a thread
function ShieldBoxService.deploy(owner: Player, character: Model, direction: Vector3)
	local model = DeployableBoxService.drop(owner, character, direction, ShieldBoxConfig)
	if model then
		model:SetAttribute(ShieldBoxConfig.StockAttribute, ShieldBoxConfig.Stock)
	end
end

-- model já chega com o tipo validado pelo controller.
-- Nada aqui pode pausar a thread: entre conferir o estoque e gastá-lo não passa outro pedido
function ShieldBoxService.use(player: Player, model: Model): Response
	local box = DeployableBoxService.getInfo(model)
	if not box or not model:HasTag(ShieldBoxConfig.Tag) then
		return reject("That's not a shield box")
	end

	local character, head = CharacterModule.findAlive(player)
	if not character or not head then
		return reject("You can't get a shield right now")
	end

	if player.Team ~= box.team then
		return reject("That's the enemy shield box")
	end

	if not canReach(character, head, box.position) then
		return reject("Shield box out of reach")
	end

	if ShieldModule.isFull(character) then
		return reject("Shield is already full")
	end

	local stock = model:GetAttribute(ShieldBoxConfig.StockAttribute)
	if type(stock) ~= "number" or stock <= 0 then
		return reject("Shield box is empty")
	end

	local granted = ShieldService.grant(character, SHIELD_PER_USE)
	if not granted.Success then
		return granted
	end

	model:SetAttribute(ShieldBoxConfig.StockAttribute, stock - 1)
	if stock - 1 <= 0 then
		DeployableBoxService.destroy(box.owner)
	end
	ProgressionService.rewardSupport(box.owner, player, "Shield")

	return granted
end

return table.freeze(ShieldBoxService)
