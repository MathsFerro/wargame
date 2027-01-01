--!strict
-- Estrutura da tela de loadout: fundo em tela cheia, janela central com o topo, as áreas do
-- loadout (seções, lista e painel do item), as das outras abas e o rodapé do "Deploy" abaixo dela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen

-- Igual acima e abaixo, para a janela ficar no centro da tela
local SIDE_BAND = config.DeployHeight + config.DeployGap

export type Layout = {
	screen: ScreenGui,
	backdrop: TextButton,
	slotColumn: Frame, -- linha das seções, acima da lista
	cardColumn: Frame, -- lista de itens da seção
	detailColumn: Frame, -- painel do item visto
	panel: Frame, -- posiciona e escala o que fica na janela e solto em volta dela
	header: Frame,
	profileColumn: Frame, -- ocupa o lugar das três colunas
	shopColumn: Frame, -- idem
	leaderboardColumn: Frame, -- idem
	updatesColumn: Frame, -- idem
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

-- Cresce em telas maiores que a de referência e encolhe nas menores que o mínimo
local function scaleFor(space: Vector2): number
	local reference = space / config.ReferenceSize
	local minimum = space / config.MinSize
	local growth = math.max(1, math.min(reference.X, reference.Y))

	return math.min(growth, minimum.X, minimum.Y)
end

-- Centralizada na tela inteira, inclusive sobre a faixa da barra do Roblox
local function fitPanel(panel: Frame, scale: UIScale, available: Vector2)
	if available.X <= 0 or available.Y <= 0 then
		return
	end

	local space = available * config.ScreenFraction
	local factor = scaleFor(space)
	scale.Scale = factor
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(space.X / factor, space.Y / factor)
end

-- Área invisível que posiciona e escala o aviso, a janela e o rodapé juntos
local function createPanel(backdrop: GuiObject, connections: { RBXScriptConnection }): Frame
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundTransparency = 1
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Parent = backdrop
	local scale = Instance.new("UIScale")
	scale.Parent = panel

	local function fit()
		fitPanel(panel, scale, backdrop.AbsoluteSize)
	end
	table.insert(connections, backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	fit()

	return panel
end

local function createWindow(panel: Instance): Frame
	local window = SettingsElements.createFrame(ui.BodyColor, ui.BodyTransparency, panel)
	window.Name = "Window"
	window.Position = UDim2.fromOffset(0, SIDE_BAND)
	window.Size = UDim2.new(1, 0, 1, -SIDE_BAND * 2)
	SettingsElements.addCorner(window)
	SettingsElements.addBorder(ui.BorderColor, window)

	return window
end

-- Recebe as abas. O canto direito fica livre para o killfeed
local function createHeader(window: Instance): Frame
	local header = SettingsElements.createFrame(ui.HeaderColor, 0, window)
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, config.HeaderHeight)

	return header
end

local function createFooter(panel: Instance): Frame
	local footer = Instance.new("Frame")
	footer.Name = "Footer"
	footer.BackgroundTransparency = 1
	footer.AnchorPoint = Vector2.new(0, 1)
	footer.Position = UDim2.fromScale(0, 1)
	footer.Size = UDim2.new(1, 0, 0, config.DeployHeight)
	footer.Parent = panel

	return footer
end

local function createColumn(name: string, x: UDim, width: UDim, window: Instance): Frame
	local top = config.HeaderHeight + config.Gap
	local column = Instance.new("Frame")
	column.Name = name
	column.Position = UDim2.new(x.Scale, x.Offset, 0, top)
	column.Size = UDim2.new(width.Scale, width.Offset, 1, -(top + config.Gap))
	column.BackgroundTransparency = 1
	column.Parent = window

	return column
end

-- Lado esquerdo do loadout: a linha das seções e, abaixo dela, a lista de itens
local function createListColumns(width: UDim, window: Instance): (Frame, Frame)
	local x = UDim.new(0, config.Padding)
	local listTop = config.SectionHeight + config.Gap

	local sections = createColumn("Slots", x, width, window)
	sections.Size = UDim2.new(width.Scale, width.Offset, 0, config.SectionHeight)
	-- A área de toque das seções passa por cima do começo da lista
	sections.ZIndex = 2

	local items = createColumn("Weapons", x, width, window)
	items.Position += UDim2.fromOffset(0, listTop)
	items.Size -= UDim2.fromOffset(0, listTop)

	return sections, items
end

function LoadoutLayout.create(playerGui: Instance): Layout
	local screen = createScreen(playerGui)
	local connections: { RBXScriptConnection } = {}
	local backdrop = createBackdrop(screen)
	MenuClickSound.watch(screen, { backdrop })
	local panel = createPanel(backdrop, connections)
	local window = createWindow(panel)
	local header = createHeader(window)

	-- A lista e o painel do item dividem a janela, com um padding entre eles e até as bordas
	local padding = config.Padding
	local listScale = config.ListColumnScale
	local listWidth = UDim.new(listScale, -padding * 1.5)
	local detailLeft = UDim.new(listScale, padding / 2)
	local detailWidth = UDim.new(1 - listScale, -padding * 1.5)
	local slotColumn, cardColumn = createListColumns(listWidth, window)

	local fullWidth = UDim.new(1, -padding * 2)

	return {
		screen = screen,
		backdrop = backdrop,
		slotColumn = slotColumn,
		cardColumn = cardColumn,
		detailColumn = createColumn("Details", detailLeft, detailWidth, window),
		panel = panel,
		header = header,
		profileColumn = createColumn("Profile", UDim.new(0, padding), fullWidth, window),
		shopColumn = createColumn("Shop", UDim.new(0, padding), fullWidth, window),
		leaderboardColumn = createColumn("Leaderboard", UDim.new(0, padding), fullWidth, window),
		updatesColumn = createColumn("Updates", UDim.new(0, padding), fullWidth, window),
		footer = createFooter(panel),
		connections = connections,
	}
end

return table.freeze(LoadoutLayout)
