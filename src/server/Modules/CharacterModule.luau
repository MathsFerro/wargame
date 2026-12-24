--!strict
-- Consultas sobre o personagem de um jogador no server.

local CharacterModule = {}

-- Retorna o personagem vivo e a cabeça dele, ou nil se o jogador não puder agir
function CharacterModule.findAlive(player: Player): (Model?, BasePart?)
	local character = player.Character
	if not character or not character:IsDescendantOf(workspace) then
		return nil, nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	if not humanoid or humanoid.Health <= 0 or not head or not head:IsA("BasePart") then
		return nil, nil
	end

	return character, head
end

return table.freeze(CharacterModule)
