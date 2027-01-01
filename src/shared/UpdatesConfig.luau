--!strict
-- Aba de novidades (UPDATES) da tela de loadout: versões, textos, medidas e limite de pedidos.
--
-- Para registrar uma novidade, mexa só em VERSIONS:
-- - A versão do topo é a em andamento, e é a que fica salva como vista. Uma versão nova entra no topo,
--   já com a primeira linha: sem linhas, ela acenderia o selo à toa.
-- - Number é X.Y.Z, sempre maior que o da versão anterior.
-- - Uma seção com Title é uma categoria; sem Title, é uma lista simples, como a de uma versão só de
--   correções.
-- - Cada linha é em inglês, curta, com no máximo 60 letras, e só fala do que o jogador percebe.

export type Section = { Title: string?, Lines: { string } }
export type Version = { Number: string, Sections: { Section } }

-- Da mais nova para a mais antiga
local VERSIONS: { Version } = {
	{
		Number = "1.0.0",
		Sections = {
			{
				Title = "GAME",
				Lines = {
					"Capture the Flag: first team to 5 wins!",
					"Sprint, crawl and lean around corners",
				},
			},
			{
				Title = "WEAPONS",
				Lines = {
					"21 weapons, from pistols to the Minigun",
					"Throw grenades or hide in smoke",
					"Pick up weapons dropped on the ground",
				},
			},
			{
				Title = "BUILDING",
				Lines = {
					"Dig dirt and use it to build",
					"Build walls, ramps, floors, ladders and more",
					"Fix damaged builds with your hammer",
				},
			},
			{
				Title = "GADGETS",
				Lines = {
					"Heal your team or give them shields",
					"Drop a Dirt Box or mark enemies with Binoculars",
				},
			},
			{
				Title = "MAPS",
				Lines = {
					"3 maps: Trenches, Canyon and Forest",
					"Vote for the next map after every match",
				},
			},
			{
				Title = "BOTS",
				Lines = {
					"12 vs 12: bots fill the empty spots",
				},
			},
			{
				Title = "PROGRESS",
				Lines = {
					"Earn XP, level up and unlock new gear",
					"Check your stats and the Top 100 players",
				},
			},
		},
	},
}

-- Um campo esquecido vira vazio, para não impedir o server nem a tela de loadout de iniciar. O
-- UpdatesService avisa no console
for _, version in VERSIONS do
	version.Number = tostring(version.Number or "")
	version.Sections = version.Sections or {}
	for _, section in version.Sections do
		section.Lines = section.Lines or {}
		table.freeze(section.Lines)
		table.freeze(section)
	end
	table.freeze(version.Sections)
	table.freeze(version)
end

local currentVersion = VERSIONS[1]

return table.freeze({
	Versions = table.freeze(VERSIONS),
	CurrentVersion = if currentVersion then currentVersion.Number else "",

	-- No Player, publicado pelo server: true enquanto há uma versão que o jogador ainda não viu
	UnseenAttribute = "HasUnseenUpdate",
	RateLimit = table.freeze({ Burst = 4, RefillPerSecond = 1 }),

	VersionText = "VERSION {version}",

	-- Medidas em pixels. As cores são as do UiConfig e do SettingsConfig.Menu
	Panel = table.freeze({
		ContentPadding = 2, -- para a rolagem não cortar o contorno dos blocos
		ContentGap = 6,
		VersionHeight = 28,
		VersionTextSize = 22,
		TitleHeight = 20,
		TitleTextSize = 16,
		SidePadding = 8, -- dos lados de cada bloco
		BodyPadding = 4, -- acima e abaixo das linhas de um bloco
		LineHeight = 20,
		LineTextSize = 14,
		BulletSize = 6,
		BulletGap = 8, -- até o texto
	}),
})
