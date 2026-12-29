--!strict
-- Ícone de bandeira na cor do time, desenhado por código: tamanho fixo na tela, a qualquer
-- distância e através das paredes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local createFlagGlyph = require(script.Parent.createFlagGlyph)

local MARKER = FlagConfig.Marker

local function createFlagBillboard(color: Color3, parent: Instance): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "FlagMarker"
	-- Só Offset: o ícone não cresce nem encolhe com a distância
	billboard.Size = UDim2.fromOffset(MARKER.BoxSize, MARKER.BoxSize)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.ResetOnSpawn = false
	billboard.Enabled = false

	createFlagGlyph(MARKER.PoleColor, color, billboard)
	billboard.Parent = parent

	return billboard
end

return createFlagBillboard
