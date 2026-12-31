--!strict
-- Corpo dos bots: um só modelo é pedido ao Roblox, e cada nascimento usa uma cópia, sem pausar a
-- thread.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AppearanceService = require(script.Parent.Parent.Appearance.AppearanceService)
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

	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	-- Os bots ainda não andam
	root.Anchored = true
	-- O pivô do R6 pode não ser a raiz
	character:PivotTo(rootCFrame * root.CFrame:ToObjectSpace(character:GetPivot()))
	AppearanceService.dress(character)

	return character
end

return table.freeze(BotBodyFactory)
