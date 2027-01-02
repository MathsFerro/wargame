--!strict
-- Peças da Mauser C96. O corpo é a malha low poly "MauserC96/Body", com o ferrolho em "MauserC96/Bolt" e o clipe de balas em "MauserC96/Clip" (modelo em
-- tools/models/models/MauserC96.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local BOLT = "Bolt"
local CLIP = "Clip"

-- Só aparece na mão, durante a recarga
local clip = ItemMeshModule.spec("MauserC96/Clip", { Name = CLIP })
clip.IsViewModelOnly = true

local gripOffset = CFrame.new(0, -0.23, 0.15) * CFrame.Angles(math.rad(-14), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("MauserC96/Body"),
	ItemMeshModule.spec("MauserC96/Bolt", { Name = BOLT }),
	part("FrontSight", DARK, Vector3.new(0.045, 0.14, 0.06), Vector3.new(0, 0.3, -0.9)),
	part("RearSightLeft", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(-0.06, 0.33, 0.06)),
	part("RearSightRight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0.06, 0.33, 0.06)),
	clip,
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.2, -0.95),
	Parts = parts,
	BoltPartNames = table.freeze({ BOLT }),
	ClipPartName = CLIP,
})
