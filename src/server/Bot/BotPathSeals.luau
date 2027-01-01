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

-- Retorna se tapou algum furo: o caminho não serve, e o próximo cálculo já vê a peça
function BotPathSeals.seal(waypoints: { PathWaypoint }): boolean
	debug.profilebegin("BotPathSeals.seal")
	local hasSealed = false
	for index = 2, #waypoints do
		local waypoint = waypoints[index]
		-- Um pulo passa por cima
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			continue
		end

		local from = waypoints[index - 1].Position
		local hit = SceneryModule.castRay(from + PROBE_RISE, waypoint.Position - from)
		if hit and canSeal(hit.Instance :: BasePart) then
			local piece = hit.Instance :: BasePart
			BotPathShapes.add(piece, createPosts(piece))
			hasSealed = true
		end
	end

	debug.profileend()

	return hasSealed
end

return table.freeze(BotPathSeals)
