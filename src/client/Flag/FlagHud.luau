--!strict
-- Placar de capturas no topo da tela: vermelho à esquerda, azul à direita, o número do próprio
-- time entre colchetes, uma barra por time que enche em direção ao centro e o cronômetro da partida
-- no meio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local HUD = FlagConfig.Hud
local menu = SettingsConfig.Menu

local WIDTH = HUD.BoxWidth * 2 + HUD.BarWidth * 2 + HUD.LabelWidth + HUD.Gap * 4

type Side = { number: TextLabel, fill: Frame }

type State = {
	_screen: ScreenGui,
	_sides: { [string]: Side },
	_timer: TextLabel,
	_connections: { RBXScriptConnection },
}

local FlagHud = {}
FlagHud.__index = FlagHud

export type FlagHud = typeof(setmetatable({} :: State, FlagHud))

local function createFrame(x: number, width: number, height: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = UDim2.new(0, x, 0.5, 0)
	frame.Size = UDim2.fromOffset(width, height)
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

local function addBorder(parent: GuiObject)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = ui.BorderColor
	stroke.Thickness = 2
	stroke.Parent = parent
end

local function createText(textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.TextColor3 = menu.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = 0.4
	label.Parent = parent

	return label
end

-- isMirrored põe o número na ponta direita, com a barra enchendo da direita para o centro
local function createSide(x: number, color: Color3, isMirrored: boolean, parent: Instance): Side
	local boxX = if isMirrored then x + HUD.BarWidth + HUD.Gap else x
	local barX = if isMirrored then x else x + HUD.BoxWidth + HUD.Gap

	local box = createFrame(boxX, HUD.BoxWidth, HUD.Height, parent)
	box.BackgroundColor3 = color:Lerp(Color3.new(), HUD.BoxShade)
	box.BackgroundTransparency = HUD.BoxTransparency
	addBorder(box)

	local track = createFrame(barX, HUD.BarWidth, HUD.BarHeight, parent)
	track.BackgroundColor3 = ui.TrackColor
	addBorder(track)

	local fill = Instance.new("Frame")
	fill.AnchorPoint = Vector2.new(if isMirrored then 1 else 0, 0)
	fill.Position = UDim2.fromScale(if isMirrored then 1 else 0, 0)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track

	return { number = createText(HUD.NumberTextSize, box), fill = fill }
end

-- Nasce escondido: quem decide quando aparece é o controller
function FlagHud.new(playerGui: Instance): FlagHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "FlagScore"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.DisplayOrder = HUD.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local container = Instance.new("Frame")
	container.AnchorPoint = Vector2.new(0.5, 0)
	container.Size = UDim2.fromOffset(WIDTH, HUD.Height)
	container.BackgroundTransparency = 1
	container.Parent = screen

	local scale = Instance.new("UIScale")
	scale.Parent = container

	local halfWidth = HUD.BoxWidth + HUD.Gap + HUD.BarWidth
	local labelX = halfWidth + HUD.Gap
	local label = createFrame(labelX, HUD.LabelWidth, HUD.Height, container)
	label.BackgroundTransparency = 1
	local timer = createText(HUD.TimerTextSize, label)

	local caption = Instance.new("Frame")
	caption.Position = UDim2.fromOffset(labelX, HUD.Height)
	caption.Size = UDim2.fromOffset(HUD.LabelWidth, HUD.LabelHeight)
	caption.BackgroundTransparency = 1
	caption.Parent = container
	createText(HUD.LabelTextSize, caption).Text = HUD.Label

	local colors: { [string]: Color3 } = {}
	for _, settings in TeamConfig.Teams do
		colors[settings.Name] = settings.HighlightColor
	end
	local sides = {
		Red = createSide(0, colors.Red, false, container),
		Blue = createSide(labelX + HUD.LabelWidth + HUD.Gap, colors.Blue, true, container),
	}

	-- O maior entre a escala própria e a do HUD. O topo acompanha a do HUD, para o placar
	-- continuar abaixo do widget de XP
	local function applyScale()
		local hudScale = ScreenScaleModule.getScale()
		local ownScale = math.clamp(screen.AbsoluteSize.Y / HUD.ReferenceHeight, 1, HUD.MaxScale)
		scale.Scale = math.max(ownScale, hudScale)
		container.Position = UDim2.new(0.5, 0, 0, HUD.Top * hudScale)
	end
	screen.Parent = playerGui
	local connections = {
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyScale),
		ScreenScaleModule.observe(applyScale),
	}

	return setmetatable({
		_screen = screen,
		_sides = sides,
		_timer = timer,
		_connections = connections,
	}, FlagHud)
end

function FlagHud.setCaptures(self: FlagHud, teamName: string, captures: number, isOwn: boolean)
	local side = self._sides[teamName]
	side.number.Text = if isOwn then `[{captures}]` else tostring(captures)
	side.fill.Size = UDim2.fromScale(math.min(captures / MatchConfig.CaptureLimit, 1), 1)
end

function FlagHud.setTime(self: FlagHud, seconds: number)
	self._timer.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
end

function FlagHud.setVisible(self: FlagHud, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function FlagHud.Destroy(self: FlagHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return FlagHud
