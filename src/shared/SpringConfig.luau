--!strict
local SpringConfig = {
	DefaultPreset = table.freeze({
		Frequency = 4,
		DampingRatio = 0.5,
	}),
	-- A mola repousa quando todos os componentes ficam abaixo dos dois limites
	PositionRestLimit = 0.001,
	VelocityRestLimit = 0.001,
}

return table.freeze(SpringConfig)
