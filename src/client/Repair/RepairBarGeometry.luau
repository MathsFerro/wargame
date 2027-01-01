--!strict
-- Onde a barra de vida fica no mundo: sobre a peça e à frente dela, vista da câmera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

local BAR = RepairConfig.Bar
local COMMON = ConstructionSiteConfig.ProgressBar

local RepairBarGeometry = {}

-- Quanto o volume se estende, a partir do meio, na direção dada
local function getExtent(volume: VolumeModule.Volume, direction: Vector3): number
	local cframe, size = volume.cframe, volume.size

	return (
		math.abs(cframe.RightVector:Dot(direction)) * size.X
		+ math.abs(cframe.UpVector:Dot(direction)) * size.Y
		+ math.abs(cframe.LookVector:Dot(direction)) * size.Z
	) / 2
end

-- O meio do volume, e não o da peça principal: na porta, na janela e na rampa ela fica de lado. Nas
-- peças baixas, mais alto, para o chão não enterrar a barra
function RepairBarGeometry.findAnchor(volume: VolumeModule.Volume): Vector3
	local rise = math.max(0, COMMON.MinHeight - volume.size.Y / 2)

	return volume.cframe.Position + Vector3.yAxis * rise
end

-- Traz a barra para antes da peça inteira, sobre a linha de visão, para ela não sair do lugar na tela.
-- nil atrás da câmera
function RepairBarGeometry.findFrontPoint(
	volume: VolumeModule.Volume,
	anchor: Vector3,
	camera: CFrame
): Vector3?
	local look = camera.LookVector
	local depth = (anchor - camera.Position):Dot(look)
	if depth <= 0 then
		return nil
	end

	local centerDepth = (volume.cframe.Position - camera.Position):Dot(look)
	local clearDepth =
		math.max(centerDepth - getExtent(volume, look) - BAR.SurfaceGap, BAR.MinCameraDepth)

	return camera.Position + (anchor - camera.Position) * math.min(clearDepth / depth, 1)
end

return table.freeze(RepairBarGeometry)
