--!strict
-- Peças das telas em mosaico: bloco, bloco dourado, botão de fechar, gomos, botão de preço e barra
-- de comparação. Ficam sobre as peças do menu de Settings, sem mudar nenhuma delas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = ui.Tile

-- Frações de barra mais próximas que isso contam como iguais
local RATIO_TOLERANCE = 0.001

export type CompareBar = {
	track: Frame, -- quem usa a barra a posiciona por aqui
	fill: Frame,
	tick: Frame,
}

local TileElements = {}

-- Bloco escuro com borda, solto sobre o fundo da tela
function TileElements.createTile(parent: Instance): Frame
	return SettingsElements.createCard(ui.BodyColor, parent)
end

-- Bloco de destaque, com fundo e contorno dourados
function TileElements.createGoldTile(parent: Instance): Frame
	local tile = SettingsElements.createFrame(ui.GoldTileColor, 0, parent)
	SettingsElements.addCorner(tile)
	SettingsElements.addBorder(ui.GoldColor, tile)

	return tile
end

local function createTextButton(text: string, color: Color3, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.FontFace = menu.TitleFont
	button.Text = text
	button.TextColor3 = menu.TextColor
	button.TextSize = config.ButtonTextSize
	button.Selectable = false
	button.Parent = parent
	SettingsElements.addCorner(button)
	SettingsElements.addBorder(ui.BorderColor, button)

	return button
end

-- Fechar vermelho e quadrado. Quem cria o posiciona
function TileElements.createCloseButton(parent: Instance): TextButton
	local button = createTextButton(config.CloseText, ui.LockedColor, parent)
	button.Name = "Close"
	button.Size = UDim2.fromOffset(config.CloseSize, config.CloseSize)
	button.TextSize = config.CloseTextSize

	return button
end

-- Botão verde de compra. O texto, com o preço lido do Roblox, é de quem cria
function TileElements.createPriceButton(text: string, parent: Instance): TextButton
	local button = createTextButton(text, ui.DeployColor, parent)
	button.Name = "Price"

	return button
end

-- Gomos iguais, lado a lado, na largura toda do pai
function TileElements.createPips(count: number, parent: Instance): { Frame }
	local gap = config.PipGap
	local pips: { Frame } = {}
	for index = 1, count do
		local pip = SettingsElements.createFrame(ui.TrackColor, 0, parent)
		pip.Name = `Pip{index}`
		pip.Position = UDim2.new((index - 1) / count, (index - 1) * gap / count, 0, 0)
		pip.Size = UDim2.new(1 / count, -gap * (count - 1) / count, 1, 0)
		pips[index] = pip
	end

	return pips
end

-- Pinta os primeiros gomos como cheios e os demais como vazios
function TileElements.setPips(
	pips: { Frame },
	filledCount: number,
	filledColor: Color3,
	emptyColor: Color3
)
	for index, pip in pips do
		pip.BackgroundColor3 = if index <= filledCount then filledColor else emptyColor
	end
end

function TileElements.createCompareBar(parent: Instance): CompareBar
	local track = SettingsElements.createFrame(ui.TrackColor, 0, parent)
	track.Name = "Bar"

	local fill = SettingsElements.createFrame(menu.AccentColor, 0, track)
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)

	local overflow = config.CompareTickOverflow
	local tick = SettingsElements.createFrame(config.CompareTickColor, 0, track)
	tick.Name = "Tick"
	tick.AnchorPoint = Vector2.new(0.5, 0.5)
	tick.Size = UDim2.new(0, config.CompareTickWidth, 1, overflow * 2)
	tick.ZIndex = 2
	tick.Visible = false

	return { track = track, fill = fill, tick = tick }
end

local function getCompareColor(ratio: number, reference: number?): Color3
	if not reference or math.abs(ratio - reference) <= RATIO_TOLERANCE then
		return menu.AccentColor
	end

	return if ratio > reference then ui.DeployColor else ui.LockedColor
end

-- ratio e reference são frações da barra, de 0 a 1. Com reference, um traço marca o valor dele e a
-- barra fica verde se for melhor, vermelha se for pior e amarela se for igual; sem ele, amarela
function TileElements.setCompareBar(bar: CompareBar, ratio: number, reference: number?)
	local clamped = math.clamp(ratio, 0, 1)
	bar.fill.Size = UDim2.fromScale(clamped, 1)
	bar.fill.BackgroundColor3 = getCompareColor(clamped, reference)
	bar.tick.Visible = reference ~= nil
	if reference then
		bar.tick.Position = UDim2.fromScale(math.clamp(reference, 0, 1), 0.5)
	end
end

return table.freeze(TileElements)
