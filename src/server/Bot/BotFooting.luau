--!strict
-- Onde um bot pode ficar em pé perto de um ponto do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local GROUND = BotNavigationConfig.Ground
local SIDES = table.freeze({ Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis })

-- As alturas entre as quais o chão é procurado, de cima para baixo
type Span = { read top: number, read bottom: number }

local WHOLE_MAP: Span = table.freeze({ top = GROUND.ProbeHeight, bottom = GROUND.MinHeight })

local BotFooting = {}

local function findGround(position: Vector3, span: Span): Vector3?
	local result = SceneryModule.castRay(
		Vector3.new(position.X, span.top, position.Z),
		-Vector3.yAxis * (span.top - span.bottom)
	)

	return if result then result.Position else nil
end

-- O alto de um tronco ou de uma parede não serve: em volta dele, o chão está bem mais baixo
local function findStanding(position: Vector3, maxRise: number, span: Span): Vector3?
	local ground = findGround(position, span)
	if not ground then
		return nil
	end

	for _, side in SIDES do
		local around = findGround(position + side * GROUND.BodyRadius, span)
		if not around or math.abs(around.Y - ground.Y) > maxRise then
			return nil
		end
	end

	return ground
end

-- O ponto mais alto ali ou, com ele ocupado, o de um lugar ao lado
function BotFooting.findNear(position: Vector3, maxRise: number): Vector3?
	local standing = findStanding(position, maxRise, WHOLE_MAP)
	if standing then
		return standing
	end

	for _, side in SIDES do
		standing = findStanding(position + side * GROUND.AlternativeDistance, maxRise, WHOLE_MAP)
		if standing then
			return standing
		end
	end

	return nil
end

-- Na mesma altura do ponto e à vista dele. Procurado a partir do alto do mapa, um lugar embaixo de um teto
-- ou em um túnel viraria outro em cima dele
local function findLevel(point: Vector3, offset: Vector3, maxRise: number): Vector3?
	local eyes = Vector3.yAxis * GROUND.EyeHeight
	local span = { top = point.Y + GROUND.LevelProbeRise, bottom = point.Y - GROUND.LevelProbeRise }
	local standing = findStanding(point + offset, maxRise, span)
	if not standing or not SceneryModule.isVisible(point + eyes, standing + eyes) then
		return nil
	end

	return standing
end

-- Um lugar a offset do ponto ou, com ele ocupado, de outro lado do ponto
function BotFooting.findBeside(point: Vector3, offset: Vector3, maxRise: number): Vector3?
	local standing = findLevel(point, offset, maxRise)
	if standing then
		return standing
	end

	for _, side in SIDES do
		standing = findLevel(point, side * offset.Magnitude, maxRise)
		if standing then
			return standing
		end
	end

	return BotFooting.findNear(point + offset, maxRise)
end

return table.freeze(BotFooting)
