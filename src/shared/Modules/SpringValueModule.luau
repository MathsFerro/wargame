--!strict
-- Converte os tipos que a mola anima em listas de números e vice-versa.
-- Um tipo novo é só mais uma entrada em converters.

type Converter = {
	toComponents: (value: any) -> { number },
	fromComponents: (components: { number }) -> any,
}

local converters: { [string]: Converter } = {
	number = {
		toComponents = function(value: number)
			return { value }
		end,
		fromComponents = function(components)
			return components[1]
		end,
	},
	Vector2 = {
		toComponents = function(value: Vector2)
			return { value.X, value.Y }
		end,
		fromComponents = function(components)
			return Vector2.new(components[1], components[2])
		end,
	},
	Vector3 = {
		toComponents = function(value: Vector3)
			return { value.X, value.Y, value.Z }
		end,
		fromComponents = function(components)
			return Vector3.new(components[1], components[2], components[3])
		end,
	},
	UDim2 = {
		toComponents = function(value: UDim2)
			return { value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset }
		end,
		fromComponents = function(components)
			-- Offset é inteiro: arredondar evita que 99.999 vire 99
			return UDim2.new(
				components[1],
				math.round(components[2]),
				components[3],
				math.round(components[4])
			)
		end,
	},
	Color3 = {
		toComponents = function(value: Color3)
			return { value.R, value.G, value.B }
		end,
		fromComponents = function(components)
			-- A mola pode ultrapassar o alvo e sair da faixa válida de cor
			return Color3.new(
				math.clamp(components[1], 0, 1),
				math.clamp(components[2], 0, 1),
				math.clamp(components[3], 0, 1)
			)
		end,
	},
}

local SpringValueModule = {}

function SpringValueModule.isFinite(value: number): boolean
	-- NaN é o único valor diferente de si mesmo
	return value == value and math.abs(value) ~= math.huge
end

-- Com expectedKind, o valor precisa ser desse tipo
function SpringValueModule.toComponents(value: unknown, expectedKind: string?): ({ number }, string)
	local kind = typeof(value)
	local converter = converters[kind]

	if not converter then
		error(`SpringModule: tipo não suportado ({kind})`, 3)
	end

	if expectedKind and kind ~= expectedKind then
		error(`SpringModule: esperado {expectedKind}, recebido {kind}`, 3)
	end

	local components = converter.toComponents(value)
	for _, component in components do
		if not SpringValueModule.isFinite(component) then
			error(`SpringModule: o valor {kind} contém NaN ou infinito`, 3)
		end
	end

	return components, kind
end

function SpringValueModule.fromComponents(kind: string, components: { number }): any
	return converters[kind].fromComponents(components)
end

return table.freeze(SpringValueModule)
