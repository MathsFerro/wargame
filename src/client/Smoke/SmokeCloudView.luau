--!strict
-- Os gomos de uma nuvem, iguais em todos os aparelhos e em qualquer gráfico, reaproveitados por
-- pool. O formato vem do SmokeShapeModule; o desenho de cada gomo, do SmokePuff.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SmokeConfig = require(ReplicatedStorage.Shared.SmokeConfig)
local SmokePuff = require(script.Parent.SmokePuff)
local SmokeShapeModule = require(ReplicatedStorage.Shared.Modules.SmokeShapeModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

local SHAPE = SmokeConfig.Shape
local SPRITE = SmokeConfig.Sprite
-- O miolo e os gomos, seguidos dos fiapos, na ordem do SmokeShapeModule
local OPAQUE_COUNT = 1 + SHAPE.Lumps.Count
local PUFF_COUNT = OPAQUE_COUNT + SHAPE.Wisps.Count
-- Nuvens por quadro no aquecimento do pool: cada uma tem várias peças
local WARM_UP_BATCH = 1

type Pieces = { model: Model, puffs: { SmokePuff.SmokePuff } }

type State = {
	_object: Instance,
	_pieces: Pieces,
}

local folder = Instance.new("Folder")
folder.Name = "SmokeClouds"
folder.Parent = Workspace

local pool: ObjectPoolModule.ObjectPool<Pieces> = ObjectPoolModule.new({
	Create = function(): Pieces
		local model = Instance.new("Model")
		local puffs = {}
		for index = 1, PUFF_COUNT do
			table.insert(puffs, SmokePuff.new(model, index, index <= OPAQUE_COUNT))
		end

		return { model = model, puffs = puffs }
	end,
	OnAcquire = function(pieces: Pieces)
		pieces.model.Parent = folder
	end,
	OnRelease = function(pieces: Pieces)
		pieces.model.Parent = nil
	end,
	InitialSize = SmokeConfig.MaxClouds,
	BatchSize = WARM_UP_BATCH,
})

local SmokeCloudView = {}
SmokeCloudView.__index = SmokeCloudView

export type SmokeCloudView = typeof(setmetatable({} :: State, SmokeCloudView))

-- Os gomos e os fiapos, na ordem das peças
local function getPuffBalls(cloud: SmokeShapeModule.Cloud, now: number): { SmokeShapeModule.Ball }
	local balls = SmokeShapeModule.getBalls(cloud, now)
	for _, wisp in SmokeShapeModule.getWisps(cloud, now) do
		table.insert(balls, wisp)
	end

	return balls
end

-- Na cor do time do arremesso, mais escuro embaixo e mais claro no alto, como a luz numa nuvem.
-- A altura de cada gomo é a da nuvem já aberta, porque ao nascer todos estão no centro
local function paint(pieces: Pieces, cloud: SmokeShapeModule.Cloud)
	local tones = SmokeConfig.Colors[cloud.teamName] or SmokeConfig.DefaultColors
	local openedAt = cloud.endsAt - SmokeConfig.Duration + SmokeConfig.GrowDuration
	local balls = getPuffBalls(cloud, openedAt)
	for index, puff in pieces.puffs do
		local height = (balls[index].center.Y - cloud.center.Y) / SmokeConfig.Radius
		local alpha = math.clamp((height - SPRITE.ShadeBottom) / SPRITE.ShadeHeight, 0, 1)
		local color = if alpha < 0.5
			then tones[1]:Lerp(tones[2], alpha * 2)
			else tones[2]:Lerp(tones[3], alpha * 2 - 1)
		puff:paint(color)
	end
end

-- object é a nuvem replicada pelo server
function SmokeCloudView.new(object: Instance): SmokeCloudView
	local self = setmetatable({
		_object = object,
		_pieces = pool:Acquire(),
	}, SmokeCloudView)
	local cloud = SmokeVolumeModule.read(object)
	if cloud then
		paint(self._pieces, cloud)
	end
	self:update(Workspace:GetServerTimeNow())

	return self
end

function SmokeCloudView.update(self: SmokeCloudView, now: number)
	local cloud = SmokeVolumeModule.read(self._object)
	local camera = Workspace.CurrentCamera
	if not cloud or not camera then
		return
	end

	local fading = SmokeShapeModule.getDissipation(cloud, now)
	local start = SPRITE.FadeStart
	local transparency = math.clamp((fading - start) / (1 - start), 0, 1)
	local angle = (now - cloud.endsAt) * SPRITE.TurnSpeed
	local cameraPosition = camera.CFrame.Position
	local moves: SmokePuff.Moves = { parts = {}, frames = {} }
	for index, ball in getPuffBalls(cloud, now) do
		local puff = self._pieces.puffs[index]
		puff:update(ball.center, ball.radius, transparency, cameraPosition, moves)
		-- Vizinhos giram em sentidos opostos
		puff:turn(index, if index % 2 == 0 then -angle else angle)
	end

	Workspace:BulkMoveTo(moves.parts, moves.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function SmokeCloudView.Destroy(self: SmokeCloudView)
	pool:Release(self._pieces)
end

return SmokeCloudView
