--!strict
-- Onde quem usa o Self-revive volta: no local da morte ou no ponto livre mais próximo em que um
-- personagem cabe em pé.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local SlopeModule = require(ReplicatedStorage.Shared.Modules.SlopeModule)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

local config = ReviveConfig.Spot

local ROOT_ABOVE_FLOOR = Vector3.yAxis * BlockPlacementConfig.FeetBelowRoot
local SOLE = Vector3.new(CrouchConfig.HeadroomWidth, config.SoleHeight, CrouchConfig.HeadroomDepth)
local BODY = Vector3.new(
	CrouchConfig.HeadroomWidth,
	CrouchConfig.StandingHeight + CrouchConfig.HeadroomMargin - config.FloorGap,
	CrouchConfig.HeadroomDepth
)

local overlapParams = OverlapParams.new()
overlapParams.RespectCanCollide = true

-- Deslocamentos em volta do local, do mais perto para o mais longe. O primeiro é o próprio local
local function createOffsets(): { Vector3 }
	local offsets: { Vector3 } = {}
	local steps = math.floor(config.SearchRadius / config.SearchStep)
	for x = -steps, steps do
		for z = -steps, steps do
			for _, height in { 0, config.StepHeight } do
				local offset = Vector3.new(x * config.SearchStep, height, z * config.SearchStep)
				if offset.Magnitude <= config.SearchRadius then
					table.insert(offsets, offset)
				end
			end
		end
	end
	table.sort(offsets, function(first: Vector3, second: Vector3)
		return first.Magnitude < second.Magnitude
	end)

	return offsets
end

local OFFSETS = createOffsets()

local ReviveSpot = {}

-- Corpos mortos não aparecem na consulta; quem está vivo ocupa o lugar
local function hasRoom(floor: Vector3, rotation: CFrame): boolean
	local height = config.FloorGap + BODY.Y / 2
	local center = CFrame.new(floor + Vector3.yAxis * height) * rotation
	local volume = { cframe = center, size = BODY }

	for _, part in workspace:GetPartBoundsInBox(center, BODY, overlapParams) do
		-- A consulta compara caixas envolventes, que numa peça girada sobram muito
		if
			not part:FindFirstAncestorWhichIsA("Accoutrement")
			and VolumeModule.intersects(volume, VolumeModule.fromPart(part))
			and SlopeModule.touches(part, center, BODY)
		then
			return false
		end
	end

	return true
end

-- A posição da raiz de quem ficasse em pé no apoio abaixo de point. nil sem apoio
local function findStanding(point: Vector3, rotation: CFrame): Vector3?
	local floor =
		SceneryModule.findSupport(point, rotation.LookVector, SOLE, config.MaxFallDistance)

	return if floor then floor + ROOT_ABOVE_FLOOR else nil
end

-- death é a raiz do personagem na morte, só com o giro horizontal. A busca parte da altura dela, e
-- não dos pés, que mudam com o personagem deitado. Devolve a raiz do novo personagem
function ReviveSpot.find(death: CFrame): CFrame?
	local origin = death.Position
	local rotation = death.Rotation
	-- Cavado o apoio, o local da morte passa a ser o fundo do buraco
	local landing = findStanding(origin, rotation) or origin

	for _, offset in OFFSETS do
		local position = findStanding(origin + offset, rotation)
		if not position then
			continue
		end

		local distance = math.min((position - origin).Magnitude, (position - landing).Magnitude)
		if
			distance <= config.SearchRadius
			and hasRoom(position - ROOT_ABOVE_FLOOR, rotation)
			-- Nunca do outro lado de uma parede, de um teto ou do limite do mapa
			and SceneryModule.isVisible(origin, position)
		then
			return CFrame.new(position) * rotation
		end
	end

	return nil
end

return table.freeze(ReviveSpot)
