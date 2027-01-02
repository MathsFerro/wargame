--!strict
-- Cálculo do desvio do tiro, o mesmo no server, que o aplica, e no client, que o desenha.
-- Não lê o mundo nem guarda estado: quem chama mantém a rajada de cada arma. Ângulos em graus.

local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

local settings = WeaponConfig.Spread

-- Desvio acumulado pela rajada até o último tiro, e quando ele saiu
export type Bloom = { angle: number, lastShotTime: number }

export type Stance = {
	isMoving: boolean,
	isAirborne: boolean,
	isAiming: boolean,
	isOnLadder: boolean,
}

local SpreadModule = {}

SpreadModule.NO_BLOOM = table.freeze({ angle = 0, lastShotTime = 0 }) :: Bloom

-- Quanto da rajada ainda vale em `now`
function SpreadModule.getBloomAngle(weapon: WeaponConfig.Weapon, bloom: Bloom, now: number): number
	-- A recuperação só começa depois de passar a vez do próximo tiro, para a rajada não recuar
	local recoveryStart = 1 / weapon.FireRate + settings.RecoveryDelay
	local recoveryTime = math.max(now - bloom.lastShotTime - recoveryStart, 0)
	local recovered = recoveryTime * weapon.MaxBloom / settings.RecoveryDuration

	return math.max(bloom.angle - recovered, 0)
end

function SpreadModule.addShot(weapon: WeaponConfig.Weapon, bloom: Bloom, now: number): Bloom
	local angle = SpreadModule.getBloomAngle(weapon, bloom, now) + weapon.BloomPerShot

	return { angle = math.min(angle, weapon.MaxBloom), lastShotTime = now }
end

local function getStanceAngle(weapon: WeaponConfig.Weapon, stance: Stance): number
	if stance.isAirborne then
		return weapon.AirSpread * (if stance.isAiming then settings.AimAirScale else 1)
	end

	if stance.isMoving then
		return weapon.WalkSpread * (if stance.isAiming then settings.AimWalkScale else 1)
	end

	return 0
end

-- Raio do cone de um tiro que saísse agora
function SpreadModule.getAngle(
	weapon: WeaponConfig.Weapon,
	bloomAngle: number,
	stance: Stance
): number
	if stance.isOnLadder then
		return settings.LadderAngle
	end
	if not settings.IsEnabled then
		return 0
	end

	local bloomScale = if stance.isAiming then settings.AimBloomScale else 1
	local angle = getStanceAngle(weapon, stance) + bloomAngle * bloomScale

	return math.min(angle, settings.MaxAngle)
end

-- Direção sorteada de forma uniforme dentro do cone em volta da pedida
function SpreadModule.deflect(direction: Vector3, angle: number, random: Random): Vector3
	if angle <= 0 then
		return direction
	end

	local cosine = random:NextNumber(math.cos(math.rad(angle)), 1)
	local sine = math.sqrt(1 - cosine * cosine)
	local roll = random:NextNumber(0, 2 * math.pi)
	-- Na referência da direção pedida, a frente é -Z
	local offset = Vector3.new(sine * math.cos(roll), sine * math.sin(roll), -cosine)

	return CFrame.lookAlong(Vector3.zero, direction):VectorToWorldSpace(offset)
end

return table.freeze(SpreadModule)
