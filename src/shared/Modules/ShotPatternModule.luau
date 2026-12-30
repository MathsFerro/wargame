--!strict
-- Direções dos projéteis de um tiro, as mesmas no server, que decide os acertos, e no client, que
-- prevê os efeitos. O padrão é fixo: um no centro e os demais em um anel regular em volta dele.

local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

local ShotPatternModule = {}

-- O primeiro é sempre o do centro. Arma sem Pellets tem só ele
function ShotPatternModule.getDirections(
	weapon: WeaponConfig.Weapon,
	direction: Vector3
): { Vector3 }
	local directions = { direction }
	local pellets = weapon.Pellets
	if not pellets then
		return directions
	end

	local frame = CFrame.lookAlong(Vector3.zero, direction)
	local tilt = CFrame.Angles(math.rad(pellets.RingAngle), 0, 0)
	local ringCount = pellets.Count - 1
	for index = 1, ringCount do
		local roll = CFrame.Angles(0, 0, math.pi * 2 * (index - 1) / ringCount)
		table.insert(directions, (frame * roll * tilt).LookVector)
	end

	return directions
end

return table.freeze(ShotPatternModule)
