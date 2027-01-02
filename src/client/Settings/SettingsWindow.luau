--!strict
-- A janela do menu e onde ela fica. No PC e por cima da tela de loadout: no centro, em medida fixa
-- de desenho que cresce com a tela, sobre um véu que escurece o fundo. No toque, durante o jogo: no
-- alto, abaixo da barra do Roblox, à esquerda e sem véu, longe dos botões de ação e do analógico,
-- para o jogador continuar andando e pulando.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local MenuClickSound = require(script.Parent.Parent.Sound.MenuClickSound)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.SettingsElements)
local SettingsHeader = require(script.Parent.SettingsHeader)
local SettingsPages = require(script.Parent.SettingsPages)
local SettingsSidebar = require(script.Parent.SettingsSidebar)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu

-- Faixa do "X" do canto da tela, que fecha o menu no toque (ver MenuButtons)
local CLOSE_RESERVE = ui.Tile.CloseSize + ui.MenuButtons.CloseMargin

export type Window = {
	pages: SettingsPages.SettingsPages,
	closeButton: TextButton,
	resetButton: TextButton,
	connections: { RBXScriptConnection },
}

type Parts = {
	veil: TextButton,
	area: Frame,
	panel: TextButton,
	scale: UIScale,
	sizeLimit: UISizeConstraint,
	header: Frame,
	body: Frame,
	setSidebarCompact: (isCompact: boolean) -> (),
}

local SettingsWindow = {}

-- Escurece o que está atrás e engole os cliques fora da janela
local function createVeil(parent: Instance): TextButton
	local veil = Instance.new("TextButton")
	veil.Name = "Veil"
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = menu.VeilColor
	veil.BackgroundTransparency = menu.VeilTransparency
	veil.BorderSizePixel = 0
	veil.AutoButtonColor = false
	veil.Selectable = false
	veil.Text = ""
	veil.Parent = parent

	return veil
end

-- No centro, a janela tem a medida de desenho, ou o que couber dela, e só cresce com a tela: em
-- tela pequena ela perde tamanho e as listas rolam. No toque em jogo, ocupa a área até o limite
local function resize(parts: Parts, isCompact: boolean)
	local margin = menu.Margin * 2
	if isCompact then
		parts.sizeLimit.MaxSize = menu.TouchMaxSize
		parts.panel.Size = UDim2.new(1, -margin, 1, -margin)
		parts.scale.Scale = 1
		return
	end

	local available = parts.area.AbsoluteSize
	if available.X <= 0 or available.Y <= 0 then
		return
	end

	local design = menu.WindowSize
	local factor = available * menu.ScreenFraction / design
	parts.sizeLimit.MaxSize = Vector2.new(math.huge, math.huge)
	parts.panel.Size = UDim2.fromOffset(
		math.min(design.X, available.X - margin),
		math.min(design.Y, available.Y - margin)
	)
	parts.scale.Scale = math.max(1, math.min(factor.X, factor.Y))
end

-- Devolve se a janela ficou na forma do toque em jogo
local function place(parts: Parts, isTouch: boolean): boolean
	local isCompact = isTouch and not LoadoutScreenState.isOpen()
	-- No toque, a janela do centro deixa livre o canto do "X" da tela. A mesma faixa sai dos dois
	-- lados, para ela continuar no centro
	local sideReserve = if isTouch and not isCompact then CLOSE_RESERVE else 0
	SettingsElements.placeWindow(parts.area, parts.panel, isCompact)
	if isCompact then
		-- Os botões do Roblox ficam sempre por cima e cobririam o header
		local top = GuiService.TopbarInset.Max.Y
		parts.area.Position = UDim2.fromOffset(0, top)
		parts.area.Size -= UDim2.fromOffset(0, top)
	else
		parts.area.Position = UDim2.fromOffset(sideReserve, 0)
		parts.area.Size = UDim2.new(1, -sideReserve * 2, 1, 0)
	end
	parts.veil.Visible = not isCompact

	local headerHeight = if isCompact then menu.TouchHeaderHeight else menu.HeaderHeight
	parts.header.Size = UDim2.new(1, 0, 0, headerHeight)
	parts.body.Position = UDim2.fromOffset(0, headerHeight)
	parts.body.Size = UDim2.new(1, 0, 1, -headerHeight)
	parts.setSidebarCompact(isCompact)
	resize(parts, isCompact)

	return isCompact
end

local function observe(
	parts: Parts,
	closeButton: TextButton,
	resetButton: TextButton
): { RBXScriptConnection }
	local isTouch = false
	local isCompact = false
	local function refresh()
		isCompact = place(parts, isTouch)
	end

	return {
		TouchInput.observe(function(value)
			isTouch = value
			refresh()
			-- No toque quem fecha é o "X" do canto da tela (ver MenuButtons)
			closeButton.Visible = not value
			SettingsHeader.placeReset(resetButton, not value)
		end),
		LoadoutScreenState.onChanged(refresh),
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(refresh),
		parts.area:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			resize(parts, isCompact)
		end),
	}
end

function SettingsWindow.create(screen: ScreenGui): Window
	-- Criado antes da área, para ficar atrás da janela
	local veil = createVeil(screen)
	local area, panel = SettingsElements.createWindow(menu.TouchMaxSize, screen)
	MenuClickSound.watch(screen, { veil, panel })
	local scale = Instance.new("UIScale")
	scale.Parent = panel

	local body = SettingsElements.createFrame(ui.BodyColor, ui.BodyTransparency, panel)
	body.Name = "Body"
	local pages = SettingsPages.new(body)
	local setSidebarCompact = SettingsSidebar.create(body, function(category)
		pages:show(category)
	end)
	local header, closeButton, resetButton = SettingsHeader.create(panel)

	local parts: Parts = {
		veil = veil,
		area = area,
		panel = panel,
		scale = scale,
		sizeLimit = panel:FindFirstChildOfClass("UISizeConstraint") :: UISizeConstraint,
		header = header,
		body = body,
		setSidebarCompact = setSidebarCompact,
	}

	return {
		pages = pages,
		closeButton = closeButton,
		resetButton = resetButton,
		connections = observe(parts, closeButton, resetButton),
	}
end

return table.freeze(SettingsWindow)
