--!strict
-- O que no personagem pesa na precisão. O server decide com a leitura dele, e o client usa a
-- mesma para desenhar a mira.

local BlockSpaceModule = require(script.Parent.BlockSpaceModule)
local SpreadModule = require(script.Parent.SpreadModule)
local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

local StanceModule = {}

function StanceModule.read(character: Model, isAiming: boolean): SpreadModule.Stance
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return { isMoving = false, isAirborne = false, isAiming = isAiming }
	end

	local velocity = root.AssemblyLinearVelocity
	local speed = Vector2.new(velocity.X, velocity.Z).Magnitude

	return {
		isMoving = speed >= WeaponConfig.Spread.MinMovingSpeed,
		-- Vale também agachado: a sonda acompanha o HipHeight
		isAirborne = not BlockSpaceModule.isStanding(character, root),
		isAiming = isAiming,
	}
end

return table.freeze(StanceModule)
