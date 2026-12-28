--!strict
-- O formato de uma nuvem de fumaça em cada instante. Depende só da nuvem e do relógio do server,
-- então é igual em todos os clients. O desenho e o bloqueio de visão usam as mesmas bolas
-- opacas; os fiapos de borda são só enfeite.

local SmokeConfig = require(script.Parent.Parent.SmokeConfig)

local SHAPE = SmokeConfig.Shape
local GOLDEN_ANGLE = math.pi * (3 - math.sqrt(5))

export type Cloud = { center: Vector3, teamName: string, endsAt: number }
export type Ball = { center: Vector3, radius: number }

-- Um gomo em volta do centro. Distância e raio já em studs
type Puff = {
	direction: Vector3,
	distance: number,
	radius: number,
	spin: number, -- radianos por segundo em volta do eixo vertical
	bobPhase: number,
	fadeDelay: number, -- fração do desfazer em que o gomo ainda está inteiro
}

-- Espalha valores entre 0 e 1 sem sorteio. step irracional evita padrões visíveis
local function spread(index: number, step: number): number
	return (index * step) % 1
end

local function between(range: NumberRange, alpha: number): number
	return range.Min + (range.Max - range.Min) * alpha
end

local function createPuffs(layer: SmokeConfig.Layer): { Puff }
	local puffs = {}
	for index = 1, layer.Count do
		local height = layer.LowestHeight + (1 - layer.LowestHeight) * (index - 0.5) / layer.Count
		local ring = math.sqrt(1 - height * height)
		local angle = GOLDEN_ANGLE * index
		local radius = between(layer.Radius, spread(index, 0.618))
		local extent = between(layer.Extent, spread(index, 0.414))
		-- Vizinhos giram em sentidos opostos, para a fumaça parecer revolver
		local turn = if index % 2 == 0 then -1 else 1

		table.insert(puffs, {
			direction = Vector3.new(math.cos(angle) * ring, height, math.sin(angle) * ring),
			distance = (extent - radius) * SmokeConfig.Radius,
			radius = radius * SmokeConfig.Radius,
			spin = layer.Spin * (0.6 + 0.4 * spread(index, 0.732)) * turn,
			bobPhase = index * 1.7,
			fadeDelay = SHAPE.MaxFadeDelay * spread(index, 0.271),
		})
	end

	return puffs
end

local LUMPS = createPuffs(SHAPE.Lumps)
local WISPS = createPuffs(SHAPE.Wisps)

local SmokeShapeModule = {}

-- Até onde, a partir do centro, alguma bola opaca chega
SmokeShapeModule.reach = SHAPE.Lumps.Extent.Max * SmokeConfig.Radius
	+ SHAPE.BobHeight
	+ SHAPE.RiseHeight

-- Segundos desde que abriu
local function getAge(cloud: Cloud, now: number): number
	return now - (cloud.endsAt - SmokeConfig.Duration)
end

-- De 0 a 1, rápido no começo e freando no fim, como uma expansão
local function getOpenness(cloud: Cloud, now: number): number
	local remaining = 1 - math.clamp(getAge(cloud, now) / SmokeConfig.GrowDuration, 0, 1)

	return 1 - remaining * remaining
end

-- 0 até começar a se desfazer, 1 no fim
function SmokeShapeModule.getDissipation(cloud: Cloud, now: number): number
	return math.clamp(1 - (cloud.endsAt - now) / SmokeConfig.DissipateDuration, 0, 1)
end

local function getBall(
	cloud: Cloud,
	puff: Puff,
	openness: number,
	fading: number,
	now: number
): Ball
	-- Cada gomo se esvai em um momento próprio, subindo e encolhendo
	local faded = math.clamp((fading - puff.fadeDelay) / (1 - SHAPE.MaxFadeDelay), 0, 1)
	-- Pela idade, e não pelo relógio: um ângulo enorme perde a precisão e o giro salta
	local age = getAge(cloud, now)
	local offset = CFrame.Angles(0, age * puff.spin, 0) * (puff.direction * puff.distance)
	local bob = math.sin(age * SHAPE.BobSpeed + puff.bobPhase) * SHAPE.BobHeight
	local lift = Vector3.yAxis * (bob + faded * SHAPE.RiseHeight)

	return {
		center = cloud.center + (offset + lift) * openness,
		radius = puff.radius * openness * (1 - faded),
	}
end

local function addLayer(balls: { Ball }, puffs: { Puff }, cloud: Cloud, now: number)
	local openness = getOpenness(cloud, now)
	local fading = SmokeShapeModule.getDissipation(cloud, now)
	for _, puff in puffs do
		table.insert(balls, getBall(cloud, puff, openness, fading, now))
	end
end

-- As opacas: o miolo, que é o último a sumir, e os gomos. A ordem é sempre a mesma
function SmokeShapeModule.getBalls(cloud: Cloud, now: number): { Ball }
	local fading = SmokeShapeModule.getDissipation(cloud, now)
	local start = SHAPE.CoreFadeStart
	local faded = math.clamp((fading - start) / (1 - start), 0, 1)
	local radius = SHAPE.CoreRadius * SmokeConfig.Radius * getOpenness(cloud, now) * (1 - faded)

	local balls = { { center = cloud.center, radius = radius } }
	addLayer(balls, LUMPS, cloud, now)

	return balls
end

function SmokeShapeModule.getWisps(cloud: Cloud, now: number): { Ball }
	local balls = {}
	addLayer(balls, WISPS, cloud, now)

	return balls
end

return table.freeze(SmokeShapeModule)
