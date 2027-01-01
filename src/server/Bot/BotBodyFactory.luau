--!strict
-- Corpo dos bots: um só modelo é pedido ao Roblox, e cada nascimento usa uma cópia, sem pausar a
-- thread.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AppearanceService = require(script.Parent.Parent.Appearance.AppearanceService)
local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)

local template: Model? = nil

local BotBodyFactory = {}

-- Pausa a thread até o modelo chegar
function BotBodyFactory.load()
	while not template do
		local isOk, result = pcall(function()
			return Players:CreateHumanoidModelFromDescriptionAsync(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R6
			)
		end)
		if isOk then
			template = result
			return
		end

		warn(`[Bot] falha ao criar o modelo do corpo: {result}`)
		task.wait(BotConfig.TemplateRetryDelay)
	end
end

-- Pelo id, que o bot mantém em todas as vidas e que é seguido dentro do time, então os tons variam
local function getSkinTone(botId: number): Color3
	return BotConfig.SkinTones[botId % #BotConfig.SkinTones + 1]
end

-- A HumanoidDescription vazia deixa o corpo preto. O BodyColors e as peças recebem o mesmo tom,
-- porque ele repinta as peças quando o corpo entra no mundo
local function paintSkin(character: Model, tone: Color3)
	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.HeadColor3 = tone
		bodyColors.TorsoColor3 = tone
		bodyColors.LeftArmColor3 = tone
		bodyColors.RightArmColor3 = tone
		bodyColors.LeftLegColor3 = tone
		bodyColors.RightLegColor3 = tone
	end

	for _, child in character:GetChildren() do
		if child:IsA("BasePart") then
			child.Color = tone
		end
	end
end

-- O mesmo pulo dos jogadores. Sem a subida, que o Humanoid tentaria sozinho nos degraus da escada
local function setUpMovement(humanoid: Humanoid)
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = StarterPlayer.CharacterJumpHeight
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	-- Quem toca as animações é o client, que precisa encontrá-lo
	if not humanoid:FindFirstChildOfClass("Animator") then
		Instance.new("Animator").Parent = humanoid
	end
end

-- Gira o corpo para o alvo no lugar do Humanoid. Desligado até o BotFacing usá-lo
local function addTurner(root: BasePart)
	local attachment = Instance.new("Attachment")
	attachment.Name = "TurnerAttachment"
	attachment.Parent = root

	local turner = Instance.new("AlignOrientation")
	turner.Mode = Enum.OrientationAlignmentMode.OneAttachment
	turner.Attachment0 = attachment
	turner.MaxTorque = math.huge
	turner.Responsiveness = BotCombatConfig.Facing.Responsiveness
	turner.MaxAngularVelocity = BotCombatConfig.Facing.MaxTurnSpeed
	turner.Enabled = false
	turner.Parent = root
end

-- rootCFrame é onde fica a raiz. O corpo volta fora do mundo, já vestido
function BotBodyFactory.create(botId: number, name: string, rootCFrame: CFrame): Model
	local character = assert(template, "BotBodyFactory.load não terminou"):Clone()
	character.Name = name
	character:SetAttribute(BotConfig.Attributes.Id, botId)
	CollectionService:AddTag(character, BotConfig.CharacterTag)
	-- Como os personagens dos jogadores: o client não perde as peças com o streaming
	character.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	setUpMovement(humanoid)

	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = false
	addTurner(root)
	-- O pivô do R6 pode não ser a raiz
	character:PivotTo(rootCFrame * root.CFrame:ToObjectSpace(character:GetPivot()))
	paintSkin(character, getSkinTone(botId))
	AppearanceService.dress(character)

	return character
end

return table.freeze(BotBodyFactory)
