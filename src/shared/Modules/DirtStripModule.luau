--!strict
-- Faixa do monte: vários blocos de terra intactos em uma peça só. Conta como terra para apoio e
-- impacto, mas não leva dano: o server recorta antes o bloco atingido.

local BlockConfig = require(script.Parent.Parent.BlockConfig)

local DirtStripModule = {}

function DirtStripModule.isStrip(part: Instance): boolean
	return part:HasTag(BlockConfig.Mound.StripTag)
end

-- A faixa do chão só se cava com a pá e, pouco, com a granada
function DirtStripModule.isFloor(part: Instance): boolean
	return part:HasTag(BlockConfig.Floor.Tag)
end

return table.freeze(DirtStripModule)
