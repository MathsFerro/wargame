--!strict
-- Tapa os furos do cálculo de caminho em construções finas e giradas: em alguns ângulos, ele não vê uma
-- parede inteira e manda o bot atravessá-la. Só a peça em que um caminho de fato entrou ganha postes
-- invisíveis, sem giro, que ele sempre vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathShapes = require(script.Parent.BotPathShapes)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local POST_SIZE = BotNavigationConfig.SealPostSize
local PROBE_RISE = Vector3.yAxis * BotNavigationConfig.Steps.ClimbTolerance

local BotPathSeals = {}

-- Em fila ao longo da peça, de uma ponta à outra
local function createPosts(piece: BasePart): { BasePart }
	local length, height = piece.Size.X, piece.Size.Y
	local count = math.ceil(length / POST_SIZE)
	local posts: { BasePart } = {}
	for index = 1, count do
		local post = Instance.new("Part")
		post.Size = Vector3.new(POST_SIZE, height, POST_SIZE)
		local offset = length * ((index - 0.5) / count - 0.5)
		post.CFrame = CFrame.new((piece.CFrame * CFrame.new(offset, 0, 0)).Position)
		table.insert(posts, post)
	end

	return posts
end

-- As peças largas nos dois sentidos, como a rampa e o chão, não cabem em uma fila de postes, e as
-- estreitas são menores que um poste
local function canSeal(piece: BasePart): boolean
	return piece.Size.Z <= POST_SIZE
		and piece.Size.X >= BotNavigationConfig.SealMinLength
		and ConstructionModule.isPiece(piece)
		and not BotPathShapes.has(piece)
end

-- A altura em que fica o alto do que o caminho pula. A terra e o cenário não têm volume de construção
local function getTop(part: BasePart): number
	local volume = ConstructionModule.findVolume(ConstructionModule.findRoot(part))
	if volume then
		return volume.cframe.Position.Y + volume.size.Y / 2
	end

	return part.Position.Y + part.Size.Y / 2
end

-- O que fecha o trecho entre dois pontos do chão. Um pulo passa por cima do que é baixo, e quem o fecha
-- é a peça em pé sobre ele
local function findBarrier(from: Vector3, waypoint: PathWaypoint): BasePart?
	local displacement = waypoint.Position - from
	local hit = SceneryModule.castRay(from + PROBE_RISE, displacement)
	if not hit then
		return nil
	end

	local obstacle = hit.Instance :: BasePart
	local top = getTop(obstacle)
	-- Em um pulo que sobe, o raio já passa por cima do apoio e bate direto na peça de cima
	local isJumped = waypoint.Action == Enum.PathWaypointAction.Jump
		and top - from.Y <= BotNavigationConfig.Steps.MaxPlannedJump
	if not isJumped then
		return obstacle
	end

	local above = SceneryModule.castRay(Vector3.new(from.X, top, from.Z) + PROBE_RISE, displacement)

	return if above then above.Instance :: BasePart else nil
end

-- Retorna se tapou algum furo: o caminho não serve, e o próximo cálculo já vê a peça
function BotPathSeals.seal(waypoints: { PathWaypoint }): boolean
	debug.profilebegin("BotPathSeals.seal")
	local hasSealed = false
	for index = 2, #waypoints do
		local barrier = findBarrier(waypoints[index - 1].Position, waypoints[index])
		if barrier and canSeal(barrier) then
			BotPathShapes.add(barrier, createPosts(barrier))
			hasSealed = true
		end
	end

	debug.profileend()

	return hasSealed
end

return table.freeze(BotPathSeals)
