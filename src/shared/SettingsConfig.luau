--!strict
-- Settings do jogador: campos salvos, limites, salvamento e visual do menu.

local UiConfig = require(script.Parent.UiConfig)

-- Número de um controle deslizante ou texto de uma escolha
export type Value = number | string
export type Settings = { [string]: Value }

export type Field = {
	Default: number,
	Min: number,
	Max: number,
	Step: number,
	-- Quanto os botões − e + mudam por toque. Múltiplo de Step
	ButtonStep: number,
}

-- Volumes em porcentagem. 100 é o som do jogo sem ajuste
local VOLUME: Field = table.freeze({ Default = 100, Min = 0, Max = 100, Step = 1, ButtonStep = 10 })

-- Sensibilidade da câmera em porcentagem. 100 é o giro do jogo sem ajuste
local SENSITIVITY: Field =
	table.freeze({ Default = 100, Min = 20, Max = 300, Step = 5, ButtonStep = 5 })

-- Mirando pela arma, o padrão é 30% mais lento que o giro normal
local AIM_SENSITIVITY: Field =
	table.freeze({ Default = 70, Min = 20, Max = 300, Step = 5, ButtonStep = 5 })

local FIELDS: { [string]: Field } = {
	MusicVolume = VOLUME,
	SfxVolume = VOLUME,
	CameraSensitivity = SENSITIVITY,
	AimSensitivity = AIM_SENSITIVITY,
}

-- Setting que aceita apenas um dos textos da lista
export type Choice = {
	Default: string,
	Options: { string },
}

local GRAPHICS_QUALITY = table.freeze({ Low = "Low", High = "High" })
local TOGGLE = table.freeze({ Off = "Off", On = "On" })

local function createToggle(default: string): Choice
	return table.freeze({
		Default = default,
		Options = table.freeze({ TOGGLE.Off, TOGGLE.On }) :: { string },
	})
end

local CHOICES: { [string]: Choice } = {
	GraphicsQuality = table.freeze({
		Default = GRAPHICS_QUALITY.High,
		Options = table.freeze({ GRAPHICS_QUALITY.Low, GRAPHICS_QUALITY.High }),
	}),
	AimAssist = createToggle(TOGGLE.On),
	AutoFire = createToggle(TOGGLE.Off),
}

-- Textos do menu, simples para crianças. Os ícones são símbolos da fonte, sem imagens
export type Text = { Label: string, Icon: string }
export type Category = { Id: string, Label: string, Icon: string }

-- Na ordem em que aparecem; a primeira começa selecionada
local CATEGORIES: { Category } = {
	table.freeze({ Id = "AUDIO", Label = "SOUND", Icon = "\u{1F50A}" }),
	table.freeze({ Id = "GRAPHICS", Label = "GRAPHICS", Icon = "\u{1F3A8}" }),
	table.freeze({ Id = "CONTROLS", Label = "CONTROLS", Icon = "\u{1F446}" }),
}

local TEXTS: { [string]: Text } = {
	MusicVolume = table.freeze({ Label = "Music", Icon = "\u{1F3B5}" }),
	SfxVolume = table.freeze({ Label = "Sounds", Icon = "\u{1F4A5}" }),
	CameraSensitivity = table.freeze({ Label = "Look Speed", Icon = "\u{1F440}" }),
	AimSensitivity = table.freeze({ Label = "Aim Speed", Icon = "\u{1F3AF}" }),
	GraphicsQuality = table.freeze({ Label = "Quality", Icon = "\u{2728}" }),
	AimAssist = table.freeze({ Label = "Aim Assist", Icon = "\u{1F9F2}" }),
	AutoFire = table.freeze({ Label = "Auto Fire", Icon = "\u{1F52B}" }),
	Reset = table.freeze({ Label = "Reset", Icon = "\u{1F504}" }),
}

return table.freeze({
	Categories = table.freeze(CATEGORIES),
	Texts = table.freeze(TEXTS),
	Fields = table.freeze(FIELDS),
	Choices = table.freeze(CHOICES),
	GraphicsQuality = GRAPHICS_QUALITY,
	Toggle = TOGGLE,

	-- Nomes dos SoundGroups declarados no default.project.json
	SoundGroups = table.freeze({ Music = "Music", Sfx = "SFX" }),
	-- Segundos de espera antes de desistir de um SoundGroup que deveria estar no lugar
	SoundGroupTimeout = 5,
	-- O mesmo para o CameraInput dos PlayerScripts, que recebe a sensibilidade
	CameraInputTimeout = 10,

	Storage = table.freeze({
		StoreName = "PlayerData",
		-- Segundos tentando abrir a sessão antes de seguir sem salvar. Precisa passar dos cerca de
		-- 40 s que o ProfileStore leva para tomar a sessão presa em outro servidor
		SessionTimeout = 120,
		-- Segundos até gravar de novo uma compra que a gravação anterior não levou
		PurchaseSaveRetryDelay = 10,
	}),

	-- Pedidos que o server aceita de cada jogador: até Burst de uma vez, repostos por segundo
	RateLimit = table.freeze({ Burst = 5, RefillPerSecond = 1 }),
	-- Segundos entre envios do client; não pode ser menor que a reposição do server
	SendInterval = 1,

	Menu = table.freeze({
		ToggleKey = Enum.KeyCode.Y,
		DisplayOrder = 15, -- acima da tela de loadout (10) e abaixo do killfeed (20)
		-- Os botões do topo ficam acima das janelas, que passam por baixo deles
		ButtonDisplayOrder = 26, -- acima do Scoreboard (25)
		-- Janela no centro, com o fundo escurecido: no PC e por cima da tela de loadout. Medida fixa
		-- de desenho, que um UIScale uniforme leva até ScreenFraction da tela, sem encolher
		WindowSize = Vector2.new(527, 335),
		ScreenFraction = Vector2.new(0.79, 0.89),
		VeilColor = Color3.fromRGB(20, 24, 36),
		VeilTransparency = 0.45,
		-- No toque, durante o jogo, a janela fica no alto, à esquerda e sem véu. Cabe em um celular
		-- de 667x375; pode cobrir a barra de itens, bloqueada com o menu aberto
		TouchMaxSize = Vector2.new(480, 268),
		Margin = 4, -- folga mínima até as bordas da área segura
		-- No toque, faixa à direita deixada para os botões de ação e o pulo
		TouchReservedWidth = 180,
		-- No toque, faixa de baixo deixada para o círculo do analógico de movimento
		TouchReservedHeight = 96,
		HeaderHeight = 52,
		-- No toque a janela é baixa: o header encolhe até pouco mais que os botões
		TouchHeaderHeight = 48,
		-- Pixels que o dedo anda na barra antes de o gesto valer como arraste ou rolagem
		DragThreshold = 8,
		SidebarWidth = 110,
		Padding = 10, -- das janelas que ainda usam o fechar do SettingsElements
		BodyPadding = 8, -- do corpo da janela até as categorias e os ajustes, e entre eles
		BlockGap = 6, -- entre as categorias e entre os ajustes
		-- Menor lado de um alvo de toque: botão do topo, fechar, Reset, − e +
		ButtonSize = 44,
		ResetButtonWidth = 96,
		ResetTextSize = 14,
		HeaderButtonGap = 8, -- do fechar até a borda e até o Reset
		TitleInset = 14,
		-- Bloco de uma categoria, com o ícone em cima do nome
		CategoryHeight = 82,
		-- No toque em jogo, menores, para as três caberem na janela baixa
		TouchCategoryHeight = 45,
		TouchCategoryIconSize = 20,
		TouchCategoryLabelHeight = 18,
		CategoryTextSize = 12,
		CategoryIconSize = 28,
		CategoryLabelHeight = 24, -- faixa do nome, no pé do bloco
		TitleTextSize = 22,
		-- Símbolos dos botões − e +
		StepTextSize = 34,
		-- Rótulo e valor de cada ajuste
		RowTextSize = 16,
		SliderHeight = 76,
		TrackHeight = 12,
		KnobSize = Vector2.new(14, 28),
		KnobColor = Color3.new(1, 1, 1),
		-- Bloco de uma escolha, com o nome em cima das opções
		ChoiceHeight = 100,
		OptionHeight = 56,
		OptionTextSize = 18,
		OptionGap = 8, -- entre as opções e delas até as bordas do bloco
		SelectedOptionBorderColor = Color3.new(1, 1, 1),
		CornerRadius = 2,
		BorderThickness = 2,

		-- As cores das janelas estão no UiConfig. Estas também valem para o HUD
		CardColor = Color3.fromRGB(42, 45, 52),
		BorderColor = Color3.fromRGB(10, 11, 14),
		TextColor = Color3.fromRGB(240, 240, 240),
		AccentColor = Color3.fromRGB(255, 198, 36),
		CloseColor = Color3.fromRGB(255, 118, 26),
		Font = UiConfig.Font,
		TitleFont = UiConfig.TitleFont,
	}),
})
