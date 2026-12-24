--!strict
-- Solução analítica da mola amortecida x'' + 2ζωx' + ω²x = 0, em que x é a distância até o alvo.
-- Por ser exata, o resultado não depende do FPS e não explode com deltaTime grande.

local SpringSolverModule = {}

-- Perto de 1 a fórmula superamortecida divide por quase zero, então usa-se a crítica
local CRITICAL_TOLERANCE = 1e-6

-- Retorna a, b, c, d tais que: x = a * x0 + b * v0 e v = c * x0 + d * v0
function SpringSolverModule.getCoefficients(
	deltaTime: number,
	frequency: number,
	dampingRatio: number
): (number, number, number, number)
	local angularFrequency = 2 * math.pi * frequency

	if math.abs(dampingRatio - 1) < CRITICAL_TOLERANCE then
		local decay = math.exp(-angularFrequency * deltaTime)
		local travel = angularFrequency * deltaTime

		return decay * (1 + travel),
			decay * deltaTime,
			-decay * angularFrequency * travel,
			decay * (1 - travel)
	end

	if dampingRatio < 1 then
		local dampedFrequency = angularFrequency * math.sqrt(1 - dampingRatio * dampingRatio)
		local decay = math.exp(-dampingRatio * angularFrequency * deltaTime)
		local cosine = math.cos(dampedFrequency * deltaTime)
		local sine = math.sin(dampedFrequency * deltaTime) / dampedFrequency
		local damping = dampingRatio * angularFrequency * sine

		return decay * (cosine + damping),
			decay * sine,
			-decay * angularFrequency * angularFrequency * sine,
			decay * (cosine - damping)
	end

	-- Escrito assim para não perder precisão nem estourar com dampingRatio muito alto
	local spread = dampingRatio * math.sqrt(1 - 1 / (dampingRatio * dampingRatio))
	local slowRoot = -angularFrequency / (dampingRatio + spread)
	local fastRoot = -angularFrequency * (dampingRatio + spread)
	local rootDistance = slowRoot - fastRoot
	local slowDecay = math.exp(slowRoot * deltaTime)
	local fastDecay = math.exp(fastRoot * deltaTime)

	return (slowRoot * fastDecay - fastRoot * slowDecay) / rootDistance,
		(slowDecay - fastDecay) / rootDistance,
		slowRoot * fastRoot * (fastDecay - slowDecay) / rootDistance,
		(slowRoot * slowDecay - fastRoot * fastDecay) / rootDistance
end

return table.freeze(SpringSolverModule)
