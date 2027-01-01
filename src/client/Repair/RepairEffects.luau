--!strict
-- O que cada hit de reparo mostra a quem está perto: o som do martelo e, nas peças que o
-- aceitam, um tranco leve.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockDamageTracker = require(script.Parent.Parent.DestructibleBlock.BlockDamageTracker)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)
local SiteSounds = require(script.Parent.Parent.ConstructionSite.SiteSounds)

local RepairEffects = {}

function RepairEffects.play(construction: BasePart)
	local camera = workspace.CurrentCamera
	local volume = ConstructionModule.findVolume(construction)
	local position = if volume then volume.cframe.Position else construction.Position
	-- De longe nem o som toca, e o tranco move todas as peças do desenho
	local maxDistance = ConstructionSiteConfig.Sounds.MaxDistance
	if not camera or (camera.CFrame.Position - position).Magnitude > maxDistance then
		return
	end

	SiteSounds.playHit(position)
	local entry = ConstructionModule.find(construction)
	if not entry or not entry.SkipsRepairKnock then
		BlockDamageTracker.knock(construction, RepairConfig.KnockStrength)
	end
	if not RepairModule.isDamaged(construction) then
		SiteSounds.playComplete(position)
	end
end

return table.freeze(RepairEffects)
