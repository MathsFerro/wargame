--!strict
-- Onde uma caixa solta vai parar: à frente de quem a solta e sobre o primeiro apoio abaixo. Vale o
-- volume da caixa, e não só o centro, para ela não entrar em paredes e rampas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)
local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local SlopeModule = require(ReplicatedStorage.Shared.Modules.SlopeModule)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

local BOX = DeployableBoxConfig.Size
-- Folga nos lados: os postes das paredes passam da chapa e não respondem às consultas
local CLEARED_BOX = BOX
	+ Vector3.new(DeployableBoxConfig.Clearance, 0, DeployableBoxConfig.Clearance) * 2
-- A base da caixa, varrida para baixo
local SOLE = Vector3.new(BOX.X, 0.1, BOX.Z)

local overlapParams = OverlapParams.new()
overlapParams.RespectCanCollide = true

local DeployableBoxPlacement = {}

local function flatten(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- Olhando reto para cima ou para baixo, vale o lado para onde o corpo está virado. Com o corpo
-- também na vertical, um lado fixo: o Unit de um vetor nulo é NaN
local function findForward(root: BasePart, direction: Vector3): Vector3
	for _, candidate in { direction, root.CFrame.LookVector } do
		local flat = flatten(candidate)
		if flat.Magnitude > 1e-3 then
			return flat.Unit
		end
	end

	return -Vector3.zAxis
end

local function overlapsScenery(point: Vector3, forward: Vector3): boolean
	local center = CFrame.lookAlong(point + Vector3.yAxis * BOX.Y / 2, forward)
	local volume = { cframe = center, size = CLEARED_BOX }

	for _, part in workspace:GetPartBoundsInBox(center, CLEARED_BOX, overlapParams) do
		-- A consulta compara caixas envolventes, que numa peça girada sobram muito
		if
			not BlockSpaceModule.isCharacterPart(part)
			and VolumeModule.intersects(volume, VolumeModule.fromPart(part))
			and SlopeModule.touches(part, center, CLEARED_BOX)
		then
			return true
		end
	end

	return false
end

local function isFree(origin: Vector3, point: Vector3, forward: Vector3): boolean
	return SceneryModule.isVisible(origin, point) and not overlapsScenery(point, forward)
end

-- Se não há cenário nem bloco entre os dois pontos. Personagens e caixas não tampam
DeployableBoxPlacement.isVisible = SceneryModule.isVisible

-- Retorna o ponto no ar mais à frente em que a caixa cabe, e o sentido em que foi solta. Colado
-- numa parede, ela recua até para trás de quem solta
function DeployableBoxPlacement.findDropPoint(
	root: BasePart,
	direction: Vector3
): (Vector3, Vector3)
	local forward = findForward(root, direction)

	for distance = DeployableBoxConfig.DropDistance, DeployableBoxConfig.MinDropDistance, -DeployableBoxConfig.DropStep do
		local point = root.Position + forward * distance
		if isFree(root.Position, point, forward) then
			return point, forward
		end
	end

	return root.Position, forward
end

-- Onde a base da caixa assenta ao descer de point: no ponto mais alto que houver sob ela. nil se
-- não há nada embaixo
function DeployableBoxPlacement.findSupport(point: Vector3, forward: Vector3): (Vector3?, BasePart?)
	return SceneryModule.findSupport(point, forward, SOLE, DeployableBoxConfig.MaxFallDistance)
end

return table.freeze(DeployableBoxPlacement)
