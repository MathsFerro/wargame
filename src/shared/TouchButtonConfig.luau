--!strict
-- Controles de quem joga por toque: botões (tamanhos, posições e aparência), a corrida pelo
-- analógico e o dedo segurado no mundo. Medidas em pixels, no fator 1 da escala de tela; posições
-- a partir do canto inferior direito.

local LeanConfig = require(script.Parent.LeanConfig)

export type Button = {
	Size: number,
	Position: UDim2, -- no tablet
	PhonePosition: UDim2,
}

local function createButton(size: number, position: Vector2, phonePosition: Vector2): Button
	return table.freeze({
		Size = size,
		Position = UDim2.new(1, position.X, 1, position.Y),
		PhonePosition = UDim2.new(1, phonePosition.X, 1, phonePosition.Y),
	})
end

local FIRE_SIZE = 80
local AIM_SIZE = 60
local SMALL_SIZE = 50
local TEXT_BUTTON_SIZE = 60 -- do "View", que mostra texto

-- Pelo nome do botão. No celular eles se rearranjam para não cobrir a mira, a barra, a munição
-- nem o pulo do Roblox
local BUTTONS: { [string]: Button } = {
	-- Da arma e do Binóculo
	Fire = createButton(FIRE_SIZE, Vector2.new(-110, -8), Vector2.new(-97, -92)),
	Reload = createButton(SMALL_SIZE, Vector2.new(-206, -8), Vector2.new(-22, -98)),
	Aim = createButton(AIM_SIZE, Vector2.new(-206, -76), Vector2.new(-22, -166)),
	-- Do Binóculo, no lugar do "Aim"
	Zoom = createButton(AIM_SIZE, Vector2.new(-206, -76), Vector2.new(-22, -166)),
	Crouch = createButton(SMALL_SIZE, Vector2.new(-274, -76), Vector2.new(-192, -156)),
	View = createButton(TEXT_BUTTON_SIZE, Vector2.new(-278, -8), Vector2.new(-22, -232)),
	-- Lado a lado: no tablet, acima do "Aim"; no celular, no alto, fora do killfeed
	[LeanConfig.LeftButtonName] = createButton(
		SMALL_SIZE,
		Vector2.new(-264, -144),
		Vector2.new(-262, -248)
	),
	[LeanConfig.RightButtonName] = createButton(
		SMALL_SIZE,
		Vector2.new(-206, -144),
		Vector2.new(-194, -248)
	),
}

local TouchButtonConfig = {
	Buttons = table.freeze(BUTTONS),

	-- Menor lado da tela até o qual valem as posições de celular; é o limite do pulo do Roblox
	PhoneMaxAxis = 500,
	-- O que o pulo do Roblox ocupa no celular, da borda direita e de baixo. Não encolhe
	PhoneJumpArea = Vector2.new(95, 90),
	-- Quanto o pulo do Roblox ocupa em tela grande, a partir da borda direita, e a folga até ele
	JumpReach = 170,
	JumpGap = 10,

	-- Ligado, as duas cores trocam de lugar
	BackgroundColor = Color3.new(0, 0, 0),
	ContentColor = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.65,
	IconScale = 0.6, -- lado do ícone em relação ao botão
	TextSize = 16,

	-- Quanto o dedo precisa esticar o analógico, em pixels no celular, para a corrida ligar, e
	-- abaixo de quanto ela desliga. Em tela grande os dois são multiplicados por TabletScale
	SprintStickStart = 70,
	SprintStickRelease = 55,
	SprintStickTabletScale = 2,

	-- Dedo no mundo: parado por este tempo, em segundos, conta como segurado. Se antes disso
	-- andar mais que a tolerância, em pixels, é a câmera girando
	WorldHoldDelay = 0.2,
	WorldHoldTolerance = 12,
}

return table.freeze(TouchButtonConfig)
