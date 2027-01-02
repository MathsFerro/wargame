--!strict
-- Estrutura da tela de loadout: fundo em tela cheia e, logo abaixo da barra do Roblox, o conjunto com
-- o header das abas, a área de conteúdo de cada aba (todas do mesmo tamanho, com os blocos soltos
-- sobre o fundo) e o rodapé do "Deploy". A largura de desenho é fixa, e a altura acompanha a
-- proporção da tela. No mesmo lugar, mas na largura toda, a área do menu do "CHANGE".

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen

local CONTENT_TOP = config.HeaderHeight + config.Gap
-- Da altura do conjunto, o que não é do conteúdo das abas
local CONTENT_MARGIN = CONTENT_TOP + config.DeployGap + config.DeployHeight
local CHANGE_MENU_ZINDEX = 2 -- acima do conjunto

export type Layout = {
	screen: ScreenGui,
	backdrop: TextButton,
	panel: Frame, -- o conjunto. O Size dele é a medida de desenho, que muda com a tela
	header: Frame,
	mosaicColumn: Frame, -- blocos da aba "Loadout", soltos sobre o fundo
	changeMenuHost: Frame, -- nasce escondida. O Size dela é a medida de desenho
	profileColumn: Frame,
	shopColumn: Frame,
	leaderboardColumn: Frame,
	updatesColumn: Frame,
	footer: Frame,
	connections: { RBXScriptConnection },
}

-- Como o conjunto ocupa a tela
type Fit = {
	scale: number, -- a mesma nos dois eixos, para não distorcer
	height: number, -- de desenho
	top: number, -- em pixels da tela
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

-- Cresce até encostar na barra do Roblox e nas margens; a altura que sobrar vai para o conteúdo
local function getFit(available: Vector2): Fit
	local margin = config.EdgeMargin
	local top = GuiService.TopbarInset.Max.Y + config.TopbarGap
	local height = available.Y * (1 - margin) - top
	local design = config.DesignSize
	local scale = math.min(available.X * (1 - margin * 2) / design.X, height / design.Y)

	return { scale = scale, height = math.floor(height / scale), top = top }
end

-- Chama place agora e a cada mudança da tela ou da barra do Roblox
local function observeFit(
	area: GuiObject,
	connections: { RBXScriptConnection },
	place: (fit: Fit, available: Vector2) -> ()
)
	local function refresh()
		local available = area.AbsoluteSize
		if available.X > 0 and available.Y > 0 then
			place(getFit(available), available)
		end
	end
	table.insert(connections, area:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh))
	table.insert(connections, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(refresh))
	refresh()
end

local function createArea(name: string, parent: Instance): Frame
	local area = Instance.new("Frame")
	area.Name = name
	area.BackgroundTransparency = 1
	area.Parent = parent

	return area
end

-- Presa no alto, no centro da largura
local function createScaledArea(name: string, parent: Instance): (Frame, UIScale)
	local area = createArea(name, parent)
	area.AnchorPoint = Vector2.new(0.5, 0)
	area.Size = UDim2.fromOffset(config.DesignSize.X, config.DesignSize.Y)
	local scale = Instance.new("UIScale")
	scale.Parent = area

	return area, scale
end

-- Posiciona e escala a janela e o rodapé juntos
local function createPanel(backdrop: GuiObject, connections: { RBXScriptConnection }): Frame
	local panel, scale = createScaledArea("Panel", backdrop)
	observeFit(backdrop, connections, function(fit)
		scale.Scale = fit.scale
		panel.Position = UDim2.new(0.5, 0, 0, fit.top)
		panel.Size = UDim2.fromOffset(config.DesignSize.X, fit.height)
	end)

	return panel
end

-- Do header ao "Deploy": a área de todas as abas
local function createColumn(name: string, panel: Instance): Frame
	local column = createArea(name, panel)
	column.Position = UDim2.fromOffset(0, CONTENT_TOP)
	column.Size = UDim2.new(1, 0, 1, -CONTENT_MARGIN)

	return column
end

local function createFooter(panel: Instance): Frame
	local footer = createArea("Footer", panel)
	footer.AnchorPoint = Vector2.new(0, 1)
	footer.Position = UDim2.fromScale(0, 1)
	footer.Size = UDim2.new(1, 0, 0, config.DeployHeight)

	return footer
end

-- Recebe as abas. O canto direito fica livre para o killfeed
local function createHeader(panel: Instance): Frame
	local header = SettingsElements.createCard(ui.HeaderColor, panel)
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, config.HeaderHeight)

	return header
end

-- Tem a escala, o topo e o pé do conjunto, mas enche a largura da tela, com o contorno por dentro
-- desse espaço. Quem o abre esconde o conjunto: só "Active" não segura o clique nos botões atrás
local function createChangeMenuHost(
	backdrop: GuiObject,
	connections: { RBXScriptConnection }
): Frame
	local host, scale = createScaledArea("ChangeMenu", backdrop)
	host.Active = true
	host.ZIndex = CHANGE_MENU_ZINDEX
	host.Visible = false

	local border = config.ChangeMenu.BorderThickness
	local sideMargin = config.ChangeMenu.ScreenMargin
	observeFit(backdrop, connections, function(fit, available)
		scale.Scale = fit.scale
		host.Position = UDim2.new(0.5, 0, 0, fit.top + border * fit.scale)
		host.Size = UDim2.fromOffset(
			math.floor(available.X / fit.scale) - sideMargin * 2,
			fit.height - border * 2
		)
	end)

	return host
end

-- Medida de desenho da área das abas
function LoadoutLayout.getContentSize(layout: Layout): Vector2
	local size = layout.panel.Size

	return Vector2.new(size.X.Offset, size.Y.Offset - CONTENT_MARGIN)
end

function LoadoutLayout.create(playerGui: Instance): Layout
	local screen = createScreen(playerGui)
	local connections: { RBXScriptConnection } = {}
	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })
	local panel = createPanel(backdrop, connections)

	return {
		screen = screen,
		backdrop = backdrop,
		panel = panel,
		header = createHeader(panel),
		mosaicColumn = createColumn("Mosaic", panel),
		changeMenuHost = createChangeMenuHost(backdrop, connections),
		profileColumn = createColumn("Profile", panel),
		shopColumn = createColumn("Shop", panel),
		leaderboardColumn = createColumn("Leaderboard", panel),
		updatesColumn = createColumn("Updates", panel),
		footer = createFooter(panel),
		connections = connections,
	}
end

return table.freeze(LoadoutLayout)
