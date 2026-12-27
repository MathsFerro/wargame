--!strict
-- Linha do HUD: o ícone à esquerda, na coluna de quem usa, e o valor à direita.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = require(ReplicatedStorage.Shared.HudRowConfig)

local HudRow = {}

HudRow.WIDTH = CONFIG.IconSize + CONFIG.IconGap + CONFIG.TextWidth

return table.freeze(HudRow)
