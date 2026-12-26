--!strict
-- Estrutura da tela de loadout: fundo em tela cheia, janela central com o topo e três colunas, o
-- aviso solto acima dela e o rodapé do "Deploy" abaixo.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local TITLE = "LOADOUT"
local TITLE_SIZE = 20
local TITLE_WIDTH = 120
local BALANCE_SIZE = Vector2.new(72, 28)
local BALANCE_TEXT_SIZE = 18
-- Ainda não há moedas no jogo
local BALANCE = 0
local WARNING_TEXT = "⚠ Your loadout will update when you respawn"
-- Igual acima e abaixo, para a janela ficar no centro da tela
local SIDE_BAND = config.DeployHeight + config.DeployGap

export type Layout = {
	screen: ScreenGui,
	backdrop: TextButton,
	slotColumn: Frame,
	cardColumn: Frame,
	detailColumn: Frame,
	footer: Frame,
	warning: TextLabel,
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
	backdrop.BackgroundColor3 = config.BackdropColor
	backdrop.BackgroundTransparency = config.BackdropTransparency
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

-- Centralizada, mas nunca por baixo dos botões do Roblox
local function fitPanel(panel: Frame, scale: UIScale, available: Vector2)
	if available.X <= 0 or available.Y <= 0 then
		return
	end

	local space = available * config.ScreenFraction
	local factor = scaleFor(space)
	-- O aviso pode ficar na faixa da barra do Roblox, cujo meio é livre; a janela não
	local windowLimit = GuiService.TopbarInset.Height - SIDE_BAND * factor
	local top = math.max((available.Y - space.Y) / 2, windowLimit)
	scale.Scale = factor
	panel.Position = UDim2.new(0.5, 0, 0, top)
	panel.Size = UDim2.fromOffset(space.X / factor, space.Y / factor)
end

-- Área invisível que posiciona e escala o aviso, a janela e o rodapé juntos
local function createPanel(backdrop: GuiObject, connections: { RBXScriptConnection }): Frame
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundTransparency = 1
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Parent = backdrop
	local scale = Instance.new("UIScale")
	scale.Parent = panel

	local function fit()
		fitPanel(panel, scale, backdrop.AbsoluteSize)
	end
	table.insert(connections, backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	table.insert(connections, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit))
	fit()

	return panel
end

local function createWindow(panel: Instance): Frame
	local window = SettingsElements.createFrame(menu.BodyColor, menu.BodyTransparency, panel)
	window.Name = "Window"
	window.Position = UDim2.fromOffset(0, SIDE_BAND)
	window.Size = UDim2.new(1, 0, 1, -SIDE_BAND * 2)

	return window
end

-- O saldo fica junto do título: o canto direito é do killfeed
local function createHeader(window: Instance)
	local header = SettingsElements.createFrame(menu.HeaderColor, menu.HeaderTransparency, window)
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, config.HeaderHeight)

	local title = SettingsElements.createLabel(TITLE, TITLE_SIZE, header)
	title.FontFace = menu.TitleFont
	title.Position = UDim2.fromOffset(config.Padding * 2, 0)
	title.Size = UDim2.new(0, TITLE_WIDTH, 1, 0)

	local balance = LoadoutElements.createCoinAmount(BALANCE, BALANCE_TEXT_SIZE, header)
	balance.Name = "Balance"
	balance.AnchorPoint = Vector2.new(0, 0.5)
	balance.Position = UDim2.new(0, config.Padding * 2 + TITLE_WIDTH, 0.5, 0)
	balance.Size = UDim2.fromOffset(BALANCE_SIZE.X, BALANCE_SIZE.Y)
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

local function createWarning(panel: Instance): TextLabel
	local warning = SettingsElements.createLabel(WARNING_TEXT, config.WarningTextSize, panel)
	warning.Name = "Warning"
	warning.FontFace = menu.TitleFont
	warning.TextColor3 = config.WarningColor
	warning.TextStrokeTransparency = 0
	warning.TextXAlignment = Enum.TextXAlignment.Center
	warning.Size = UDim2.new(1, 0, 0, config.DeployHeight)
	warning.Visible = false

	return warning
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

function LoadoutLayout.create(playerGui: Instance): Layout
	local screen = createScreen(playerGui)
	local connections: { RBXScriptConnection } = {}
	local backdrop = createBackdrop(screen)
	local panel = createPanel(backdrop, connections)
	local window = createWindow(panel)
	createHeader(window)

	local padding = config.Padding
	local slotWidth = config.SlotColumnWidth
	local detailWidth = config.DetailColumnWidth
	local cardsLeft = padding * 2 + slotWidth
	local cardsWidth = UDim.new(1, -(cardsLeft + detailWidth + padding * 2))
	local detailLeft = UDim.new(1, -(detailWidth + padding))

	return {
		screen = screen,
		backdrop = backdrop,
		slotColumn = createColumn("Slots", UDim.new(0, padding), UDim.new(0, slotWidth), window),
		cardColumn = createColumn("Weapons", UDim.new(0, cardsLeft), cardsWidth, window),
		detailColumn = createColumn("Details", detailLeft, UDim.new(0, detailWidth), window),
		footer = createFooter(panel),
		warning = createWarning(panel),
		connections = connections,
	}
end

return table.freeze(LoadoutLayout)
