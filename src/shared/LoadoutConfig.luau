--!strict
-- Pedidos, tempos, atributos exibidos e medidas da tela de loadout. Medidas em pixels. Cores e
-- fontes em comum vêm do SettingsConfig.Menu, para as duas telas terem o mesmo estilo.

local GadgetConfig = require(script.Parent.GadgetConfig)
local ThrowableConfig = require(script.Parent.ThrowableConfig)
local WeaponConfig = require(script.Parent.WeaponConfig)

export type Slot = WeaponConfig.Slot | "Gadget" | "Throwable"

-- Id do item escolhido em cada slot
export type Loadout = {
	Primary: string,
	Secondary: string,
	Gadget: string,
	Throwable: string,
}

-- Barra de um atributo do WeaponConfig: vazia em Empty e cheia em Full. Com Empty maior que Full,
-- o valor menor é o melhor
export type Stat = {
	Attribute: string,
	Label: string,
	Unit: string,
	Empty: number,
	Full: number,
}

local STATS: { Stat } = {
	{ Attribute = "BodyDamage", Label = "DAMAGE", Unit = "", Empty = 0, Full = 25 },
	{ Attribute = "FireRate", Label = "FIRE RATE", Unit = "/s", Empty = 0, Full = 10 },
	{ Attribute = "ReloadDuration", Label = "RELOAD", Unit = " s", Empty = 4, Full = 0 },
	{ Attribute = "MagazineSize", Label = "MAGAZINE", Unit = "", Empty = 0, Full = 40 },
}

for _, stat in STATS do
	table.freeze(stat)
end

local LoadoutConfig = {
	-- Já marcado na primeira abertura da tela
	DefaultLoadout = table.freeze({
		Primary = WeaponConfig.DefaultWeapons.Primary,
		Secondary = WeaponConfig.DefaultWeapons.Secondary,
		Gadget = GadgetConfig.DefaultGadget,
		Throwable = ThrowableConfig.DefaultThrowable,
	}),
	-- Abre a tela no PC; com o jogador vivo, também a fecha
	ToggleKey = Enum.KeyCode.T,
	-- Segundos entre pedidos do mesmo tipo (Deploy, Edit Loadout ou salvar)
	RequestCooldown = 0.5,
	-- Segundos a mais na contagem do client: o server pode perceber a morte depois dele
	CountdownMargin = 0.5,
	-- Segundos sem o personagem até o "Deploy" liberar de novo. Cobre a definição do time e uma
	-- nova tentativa de nascimento do server
	SpawnTimeout = 15,

	-- Na ordem do painel de detalhes
	Stats = table.freeze(STATS),

	Screen = table.freeze({
		DisplayOrder = 10,
		-- Fração da tela do conjunto aviso, janela e "Deploy". Abaixo de MinSize, o conteúdo é reduzido;
		-- acima de ReferenceSize, ampliado.
		ScreenFraction = Vector2.new(0.8, 0.9),
		MinSize = Vector2.new(600, 354),
		ReferenceSize = Vector2.new(900, 494),
		HeaderHeight = 32,
		Padding = 8,
		Gap = 4,
		SlotColumnWidth = 150,
		SlotGap = 3,
		DetailColumnWidth = 210,
		TrailHeight = 18,
		CardHeight = 104,
		DeployHeight = 44,
		DeployWidth = 360,
		DeployGap = 10, -- entre a janela e o que fica solto acima e abaixo dela
		NameHeight = 24,
		StatRowHeight = 18,
		EquipHeight = 38,

		BackdropColor = Color3.fromRGB(15, 15, 20),
		BackdropTransparency = 0.2,
		-- Morto e com o respawn liberado, o fundo esconde o jogo
		DarkBackdropTransparency = 0,
		DarkenDuration = 0.4,
		WarningColor = Color3.fromRGB(255, 215, 0),
		WarningTextSize = 24,
		DeployColor = Color3.fromRGB(46, 184, 76),
		DisabledButtonColor = Color3.fromRGB(80, 80, 85),
		EquippedMarkColor = Color3.fromRGB(46, 150, 70),
		DarkTextColor = Color3.fromRGB(20, 14, 8), -- sobre o amarelo de destaque
	}),
}

return table.freeze(LoadoutConfig)
