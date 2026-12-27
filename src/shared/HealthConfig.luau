--!strict
-- Regeneração de vida e barras de vida e escudo no HUD. Tempos em segundos e medidas em pixels.

local InventoryConfig = require(script.Parent.InventoryConfig)
local SettingsConfig = require(script.Parent.SettingsConfig)

local MARGIN = 12
local GAP_ABOVE_THUMBSTICK = 8
-- Topo do analógico clássico em tela grande de toque, o mais alto dos dois (TouchThumbstick)
local BIG_THUMBSTICK_TOP = 210
-- Faixa de baixo que o círculo do analógico ocupa no celular
local THUMBSTICK_HEIGHT = SettingsConfig.Menu.TouchReservedHeight

local HealthConfig = {
	Regeneration = table.freeze({
		Delay = 10, -- sem tomar dano até a vida começar a voltar
		Amount = 1, -- de vida a cada intervalo
		Interval = 1,
	}),
	-- No canto inferior esquerdo
	Hud = table.freeze({
		LeftMargin = MARGIN,
		BottomOffset = MARGIN, -- com mouse e teclado
		-- No toque, acima do círculo do analógico de movimento
		PhoneBottomOffset = THUMBSTICK_HEIGHT + GAP_ABOVE_THUMBSTICK,
		BigTouchBottomOffset = BIG_THUMBSTICK_TOP + GAP_ABOVE_THUMBSTICK,
		-- Acima da barra de itens e do nome do item, na janela estreita com mouse e teclado
		RaisedBottomOffset = InventoryConfig.MarginBottom
			+ InventoryConfig.EquippedSize
			+ InventoryConfig.Name.Gap
			+ InventoryConfig.Name.Height
			+ 4,
		-- Mesmo limite do menor lado da tela que o analógico e os botões de toque usam
		PhoneMaxAxis = InventoryConfig.TouchButtons.PhoneMaxAxis,
		ObstacleGap = 8, -- folga mínima até a barra de itens
		TextColor = Color3.fromRGB(255, 255, 255),
		LowTextColor = Color3.fromRGB(255, 100, 95),
		TextStrokeTransparency = 0.4,
		LowFraction = 0.3, -- vermelho com esta fração da vida ou menos

		BarWidth = 140,
		HealthBarHeight = 14,
		ShieldBarHeight = 11,
		BarGap = 3, -- entre o escudo, em cima, e a vida
		NumberGap = 8, -- entre a barra de vida e a porcentagem
		NumberWidth = 44, -- cabe "100%"
		NumberTextSize = 16,
		HealthColors = table.freeze({
			Top = Color3.fromRGB(128, 224, 100),
			Bottom = Color3.fromRGB(66, 190, 58),
		}),
		LowHealthColors = table.freeze({
			Top = Color3.fromRGB(255, 122, 122),
			Bottom = Color3.fromRGB(236, 66, 66),
		}),
	}),
	-- Ainda sem regra de jogo: a barra só mostra o valor fixo abaixo
	Shield = table.freeze({
		Segments = 3,
		SegmentGap = 4,
		PreviewFraction = 1,
		Colors = table.freeze({
			Top = Color3.fromRGB(116, 196, 255),
			Bottom = Color3.fromRGB(48, 142, 238),
		}),
	}),
}

return table.freeze(HealthConfig)
