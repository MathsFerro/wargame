--!strict
-- As peças de uma nuvem, iguais em todos os aparelhos e em qualquer gráfico, reaproveitadas por
-- pool. O formato vem do SmokeShapeModule.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SmokeConfig = require(ReplicatedStorage.Shared.SmokeConfig)
local SmokeShapeModule = require(ReplicatedStorage.Shared.Modules.SmokeShapeModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

local SHAPE = SmokeConfig.Shape
-- O miolo e os gomos, seguidos dos fiapos, na ordem do SmokeShapeModule
local OPAQUE_COUNT = 1 + SHAPE.Lumps.Count
local PART_COUNT = OPAQUE_COUNT + SHAPE.Wisps.Count
-- Nuvens por quadro no aquecimento do pool: cada uma tem várias peças
local WARM_UP_BATCH = 1

type Pieces = { model: Model, parts: { BasePart } }

type State = {
	_object: Instance,
	_pieces: Pieces,
	-- O último valor gravado em cada peça
	_radii: { number },
	_transparencies: { number },
}

local folder = Instance.new("Folder")
folder.Name = "SmokeClouds"
folder.Parent = Workspace

local function createBall(parent: Instance): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	-- Sem Neon nem vidro, que mudam com o nível gráfico
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent

	return part
end

local pool: ObjectPoolModule.ObjectPool<Pieces> = ObjectPoolModule.new({
	Create = function(): Pieces
		local model = Instance.new("Model")
		local parts: { BasePart } = {}
		for _ = 1, PART_COUNT do
			table.insert(parts, createBall(model))
		end

		return { model = model, parts = parts }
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

-- A do time do arremesso, que não muda enquanto a nuvem existe. Os gomos alternam os tons, o
-- miolo leva o do meio e os fiapos, o mais claro
local function paint(pieces: Pieces, teamName: string)
	local tones = SmokeConfig.Colors[teamName] or SmokeConfig.DefaultColors
	for index, part in pieces.parts do
		local tone = if index == 1
			then tones[2]
			elseif index <= OPAQUE_COUNT then tones[index % #tones + 1]
			else tones[#tones]
		part.Color = tone
	end
end

-- object é a nuvem replicada pelo server
function SmokeCloudView.new(object: Instance): SmokeCloudView
	local self = setmetatable({
		_object = object,
		_pieces = pool:Acquire(),
		_radii = {} :: { number },
		_transparencies = {} :: { number },
	}, SmokeCloudView)
	local cloud = SmokeVolumeModule.read(object)
	if cloud then
		paint(self._pieces, cloud.teamName)
	end
	self:update(Workspace:GetServerTimeNow())

	return self
end

-- Só grava o que mudou: parada, a nuvem não muda de tamanho nem de transparência
local function apply(self: SmokeCloudView, index: number, radius: number, transparency: number)
	local part = self._pieces.parts[index]
	if self._radii[index] ~= radius then
		self._radii[index] = radius
		part.Size = Vector3.one * radius * 2
	end
	if self._transparencies[index] ~= transparency then
		self._transparencies[index] = transparency
		part.Transparency = transparency
	end
end

function SmokeCloudView.update(self: SmokeCloudView, now: number)
	local cloud = SmokeVolumeModule.read(self._object)
	if not cloud then
		return
	end

	local balls = SmokeShapeModule.getBalls(cloud, now)
	for _, wisp in SmokeShapeModule.getWisps(cloud, now) do
		table.insert(balls, wisp)
	end

	local fading = SmokeShapeModule.getDissipation(cloud, now)
	local wispTransparency = SHAPE.WispTransparency + (1 - SHAPE.WispTransparency) * fading
	local frames = table.create(PART_COUNT)
	for index, ball in balls do
		-- O Size tem um mínimo: sem raio, a peça precisa sumir
		local visible = if index > OPAQUE_COUNT then wispTransparency else 0
		apply(self, index, ball.radius, if ball.radius > 0 then visible else 1)
		frames[index] = CFrame.new(ball.center)
	end

	Workspace:BulkMoveTo(self._pieces.parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function SmokeCloudView.Destroy(self: SmokeCloudView)
	pool:Release(self._pieces)
end

return SmokeCloudView
