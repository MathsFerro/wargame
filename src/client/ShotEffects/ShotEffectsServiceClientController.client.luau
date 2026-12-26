--!strict
-- Entrada dos efeitos de tiro no client.

local ShotEffects = require(script.Parent.ShotEffects)
local ShotEffectsServiceClient = require(script.Parent.ShotEffectsServiceClient)

ShotEffectsServiceClient.onShot(ShotEffects.playShot)
