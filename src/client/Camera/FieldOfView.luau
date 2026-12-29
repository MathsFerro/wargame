--!strict
-- Único que escreve o campo de visão. Cada efeito informa quanto soma ao normal, e um não apaga
-- o do outro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

export type Source = "Aim" | "Binoculars" | "Sprint"

local offsets: { [Source]: number } = {}

local FieldOfView = {}

function FieldOfView.setOffset(source: Source, offset: number)
	offsets[source] = offset

	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local fieldOfView = ViewModelConfig.NormalFieldOfView
	for _, value in offsets do
		fieldOfView += value
	end
	if camera.FieldOfView ~= fieldOfView then
		camera.FieldOfView = fieldOfView
	end
end

return table.freeze(FieldOfView)
