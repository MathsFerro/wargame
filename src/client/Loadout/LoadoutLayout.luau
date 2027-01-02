--!strict
-- Estrutura da tela de loadout: fundo em tela cheia e, no centro, o conjunto de medida fixa com a
-- faixa livre do topo, o header das abas, a área de conteúdo de cada aba (todas do mesmo tamanho, com
-- os blocos soltos sobre o fundo) e o rodapé do "Deploy". Por cima de tudo, a área do menu do
-- "CHANGE", que enche a tela em qualquer proporção.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen

-- Igual acima e abaixo, para a janela ficar no centro da tela. A de cima fica livre para o botão
-- do Roblox, os botões de menu do toque e o aviso amarelo
local SIDE_BAND = config.DeployHeight + config.DeployGap
local WINDOW_SIZE = Vector2.new(config.DesignSize.X, config.DesignSize.Y - SIDE_BAND * 2)
local CONTENT_TOP = config.HeaderHeight + config.Gap
local MOSAIC_SIZE = Vector2.new(WINDOW_SIZE.X, WINDOW_SIZE.Y - CONTENT_TOP)
local WINDOW_BOUNDS = Rect.new(0, SIDE_BAND, WINDOW_SIZE.X, SIDE_BAND + WINDOW_SIZE.Y)
-- De todas as abas
local MOSAIC_BOUNDS = Rect.new(0, CONTENT_TOP, MOSAIC_SIZE.X, CONTENT_TOP + MOSAIC_SIZE.Y)
local FOOTER_BOUNDS =
	Rect.new(0, config.DesignSize.Y - config.DeployHeight, config.DesignSize.X, config.DesignSize.Y)
local CHANGE_MENU_ZINDEX = 2 -- acima do conjunto

export type Layout = {
	screen: ScreenGui,
	backdrop: TextButton,
	panel: Frame, -- posiciona e escala o que fica na janela e solto em volta dela
	header: Frame,
	mosaicColumn: Frame, -- blocos da aba "Loadout", soltos sobre o fundo
	mosaicSize: Vector2, -- medida de desenho dela e das áreas das outras abas
	changeMenuHost: Frame, -- enche a tela; nasce escondida. O Size dela é a medida de desenho
	profileColumn: Frame,
	shopColumn: Frame,
	leaderboardColumn: Frame,
	updatesColumn: Frame,
	footer: Frame,
	connections: { RBXScriptConnection },
}

local LoadoutLayout = {}

local function createScreen(parent: Instance): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "Loadout"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = config.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- A extensão padrão do SafeAreaCompatibility leva o fundo até as bordas em telas com recorte
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = parent

	return screen
end

-- Cobre o jogo: engole toques e cliques e, por ser Modal, solta o cursor
local function createBackdrop(parent: Instance): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = ui.BackdropColor
	backdrop.BackgroundTransparency = ui.BackdropTransparency
	backdrop.BorderSizePixel = 0
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.Modal = true
	backdrop.Text = ""
	backdrop.Parent = parent

	return backdrop
end

-- A mesma escala nos dois eixos: o conjunto cresce até a fração da tela sem distorcer
local function getFitScale(available: Vector2): number
	local factor = available * config.ScreenFraction / config.DesignSize

	return math.min(factor.X, factor.Y)
end

-- Chama fit com a medida da área agora e a cada mudança dela
local function observeSize(
	area: GuiObject,
	connections: { RBXScriptConnection },
	fit: (available: Vector2) -> ()
)
	local function refresh()
		local available = area.AbsoluteSize
		if available.X > 0 and available.Y > 0 then
			fit(available)
		end
	end
	table.insert(connections, area:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh))
	refresh()
end

-- Área invisível, de medida fixa e centralizada na tela inteira, que posiciona e escala o aviso, a
-- janela e o rodapé juntos
local function createPanel(backdrop: GuiObject, connections: { RBXScriptConnection }): Frame
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundTransparency = 1
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(config.DesignSize.X, config.DesignSize.Y)
	panel.Parent = backdrop
	local scale = Instance.new("UIScale")
	scale.Parent = panel

	observeSize(backdrop, connections, function(available)
		scale.Scale = getFitScale(available)
	end)

	return panel
end

-- bounds: onde a área fica no pai, em medidas de desenho
local function createArea(name: string, bounds: Rect, parent: Instance): Frame
	local area = Instance.new("Frame")
	area.Name = name
	area.Position = UDim2.fromOffset(bounds.Min.X, bounds.Min.Y)
	area.Size = UDim2.fromOffset(bounds.Width, bounds.Height)
	area.BackgroundTransparency = 1
	area.Parent = parent

	return area
end

-- Recebe as abas. O canto direito fica livre para o killfeed
local function createHeader(window: Instance): Frame
	local header = SettingsElements.createCard(ui.HeaderColor, window)
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, config.HeaderHeight)

	return header
end

-- Tem a escala do conjunto, mas a medida de desenho acompanha a proporção da tela, para não sobrar
-- lado vazio. Quem o abre esconde o conjunto: só "Active" não segura o clique nos botões atrás
local function createChangeMenuHost(
	backdrop: GuiObject,
	connections: { RBXScriptConnection }
): Frame
	local host = createArea("ChangeMenu", Rect.new(Vector2.zero, config.DesignSize), backdrop)
	host.AnchorPoint = Vector2.one / 2
	host.Position = UDim2.fromScale(0.5, 0.5)
	host.Active = true
	host.ZIndex = CHANGE_MENU_ZINDEX
	host.Visible = false
	local scale = Instance.new("UIScale")
	scale.Parent = host

	observeSize(backdrop, connections, function(available)
		local factor = getFitScale(available)
		local margin = config.ChangeMenu.ScreenMargin * 2
		scale.Scale = factor
		host.Size = UDim2.fromOffset(
			math.floor(available.X / factor - margin),
			math.floor(available.Y / factor - margin)
		)
	end)

	return host
end

function LoadoutLayout.create(playerGui: Instance): Layout
	local screen = createScreen(playerGui)
	local connections: { RBXScriptConnection } = {}
	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })
	local panel = createPanel(backdrop, connections)
	local window = createArea("Window", WINDOW_BOUNDS, panel)

	return {
		screen = screen,
		backdrop = backdrop,
		panel = panel,
		header = createHeader(window),
		mosaicColumn = createArea("Mosaic", MOSAIC_BOUNDS, window),
		mosaicSize = MOSAIC_SIZE,
		changeMenuHost = createChangeMenuHost(backdrop, connections),
		profileColumn = createArea("Profile", MOSAIC_BOUNDS, window),
		shopColumn = createArea("Shop", MOSAIC_BOUNDS, window),
		leaderboardColumn = createArea("Leaderboard", MOSAIC_BOUNDS, window),
		updatesColumn = createArea("Updates", MOSAIC_BOUNDS, window),
		footer = createArea("Footer", FOOTER_BOUNDS, panel),
		connections = connections,
	}
end

return table.freeze(LoadoutLayout)
