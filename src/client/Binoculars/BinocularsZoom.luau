--!strict
-- A animação do zoom: uma mola leva junto o campo de visão e a moldura do binóculo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local BinocularsState = require(script.Parent.BinocularsState)
local FieldOfView = require(script.Parent.Parent.Camera.FieldOfView)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local ZOOM_OFFSET = BinocularsConfig.FieldOfView - ViewModelConfig.NormalFieldOfView

type State = { _spring: SpringModule.Spring<number> }

local BinocularsZoom = {}
BinocularsZoom.__index = BinocularsZoom

export type BinocularsZoom = typeof(setmetatable({} :: State, BinocularsZoom))

-- onProgress recebe de 0 (sem zoom) a 1
function BinocularsZoom.new(onProgress: (progress: number) -> ()): BinocularsZoom
	local spring = SpringModule.new(0, BinocularsConfig.ZoomSpring)
	spring:Bind(function(value)
		local progress = math.clamp(value, 0, 1)
		FieldOfView.setOffset("Binoculars", ZOOM_OFFSET * progress)
		onProgress(progress)
	end)

	return setmetatable({ _spring = spring }, BinocularsZoom)
end

function BinocularsZoom.setZoomed(self: BinocularsZoom, isZoomed: boolean)
	if isZoomed == BinocularsState.isZoomed() then
		return
	end

	BinocularsState.setZoomed(isZoomed)
	self._spring:SetTarget(if isZoomed then 1 else 0)
end

function BinocularsZoom.Destroy(self: BinocularsZoom)
	self._spring:Destroy()
	BinocularsState.setZoomed(false)
	FieldOfView.setOffset("Binoculars", 0)
end

return BinocularsZoom
