--!strict
-- Quem está com o martelo na mão e pronto para usá-lo, para posicionar e para bater.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)

local MINIMUM_DRAW_AGE = BlockPlacementConfig.DrawDuration - BlockPlacementConfig.DrawTolerance

local Builder = {}

-- Retorna o personagem vivo que está com o martelo na mão, e a cabeça dele
function Builder.find(player: Player): (Model?, BasePart?)
	local character, head = CharacterModule.findAlive(player)
	if not character or not character:FindFirstChild(BlockPlacementConfig.ToolName) then
		return nil, nil
	end

	if CharacterModule.hasSeveralTools(character) then
		return nil, nil
	end

	return character, head
end

-- Se o saque do martelo já terminou. Ele também é usado em uma escada
function Builder.hasDrawn(player: Player, character: Model): boolean
	return DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE, true)
end

return table.freeze(Builder)
