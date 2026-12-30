--!strict
-- Estrutura da tela de loadout: fundo em tela cheia, janela central com o topo, as três colunas do
-- loadout e a área do Profile, o aviso solto acima dela e o rodapé do "Deploy" abaixo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local WARNING_TEXT = "⚠ Your loadout will update when you respawn"
-- Igual acima e abaixo, para a janela ficar no centro da tela
local SIDE_BAND = config.DeployHeight + config.DeployGap

export type Layout = {
	screen: ScreenGui,
	backdrop: TextButton,
	slotColumn: Frame,
	cardColumn: Frame,
	detailColumn: Frame,
	header: Frame,
	profileColumn: Frame, -- ocupa o lugar das três colunas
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
	local header = createHeader(window)

	local padding = config.Padding
	local slotWidth = config.SlotColumnWidth
	local detailWidth = config.DetailColumnWidth
	local cardsLeft = padding * 2 + slotWidth
	local cardsWidth = UDim.new(1, -(cardsLeft + detailWidth + padding * 2))
	local detailLeft = UDim.new(1, -(detailWidth + padding))

	local profileWidth = UDim.new(1, -padding * 2)

	return {
		screen = screen,
		backdrop = backdrop,
		slotColumn = createColumn("Slots", UDim.new(0, padding), UDim.new(0, slotWidth), window),
		cardColumn = createColumn("Weapons", UDim.new(0, cardsLeft), cardsWidth, window),
		detailColumn = createColumn("Details", detailLeft, UDim.new(0, detailWidth), window),
		header = header,
		profileColumn = createColumn("Profile", UDim.new(0, padding), profileWidth, window),
		footer = createFooter(panel),
		warning = createWarning(panel),
		connections = connections,
	}
end

return table.freeze(LoadoutLayout)
