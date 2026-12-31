--!strict
-- Placar de capturas no topo da tela: azul à esquerda, vermelho à direita e o cronômetro da
-- partida no meio, com a legenda do modo embaixo. O número do próprio time ganha um contorno.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local HudBox = require(script.Parent.Parent.Hud.HudBox)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TopbarSecondRow = require(script.Parent.Parent.Hud.TopbarSecondRow)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local HUD = FlagConfig.Hud
local box = UiConfig.HudBox

local WIDTH = box.Width * 2 + HUD.TimerWidth + box.Gap * 2

type Side = { number: TextLabel, border: UIStroke }

type State = {
	_screen: ScreenGui,
	_sides: { [string]: Side },
	_timer: TextLabel,
	_connections: { RBXScriptConnection },
}

local FlagHud = {}
FlagHud.__index = FlagHud

export type FlagHud = typeof(setmetatable({} :: State, FlagHud))

local function createSide(x: number, color: Color3, parent: Instance): Side
	local frame = HudBox.createBox(parent, x, box.Width, color:Lerp(Color3.new(), box.Shade))

	local border = Instance.new("UIStroke")
	border.Color = HUD.OwnBorderColor
	border.Thickness = HUD.OwnBorderThickness
	border.LineJoinMode = Enum.LineJoinMode.Miter
	border.Enabled = false
	border.Parent = frame

	return { number = HudBox.createText(frame, box.NumberTextSize), border = border }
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
	container.Size = UDim2.fromOffset(WIDTH, box.Height)
	container.BackgroundTransparency = 1
	container.Parent = screen

	local scale = Instance.new("UIScale")
	scale.Parent = container

	local timerX = box.Width + box.Gap
	local timer = HudBox.createText(
		HudBox.createBox(container, timerX, HUD.TimerWidth, box.Color),
		box.NumberTextSize
	)

	-- Mais larga que as caixas: centralizada nelas, passa dos dois lados
	local caption = HudBox.createCaption(container, WIDTH)
	caption.Text = (HUD.Caption:gsub("{limit}", tostring(MatchConfig.CaptureLimit)))

	local colors: { [string]: Color3 } = {}
	for _, settings in TeamConfig.Teams do
		colors[settings.Name] = settings.HighlightColor
	end
	local sides = {
		Blue = createSide(0, colors.Blue, container),
		Red = createSide(timerX + HUD.TimerWidth + box.Gap, colors.Red, container),
	}

	-- O maior entre a escala própria e a do HUD. A folga do topo acompanha a do HUD
	local function applyScale()
		local hudScale = ScreenScaleModule.getScale()
		local ownScale = math.clamp(screen.AbsoluteSize.Y / HUD.ReferenceHeight, 1, HUD.MaxScale)
		scale.Scale = math.max(ownScale, hudScale)
		container.Position = UDim2.new(0.5, 0, 0, box.Top * hudScale)

		local left = screen.AbsolutePosition.X
		local halfWidth = WIDTH * scale.Scale / 2
		TopbarSecondRow.setScoreArea(left, left + screen.AbsoluteSize.X / 2 - halfWidth)
	end
	screen.Parent = playerGui
	local connections = {
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyScale),
		screen:GetPropertyChangedSignal("AbsolutePosition"):Connect(applyScale),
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
	side.number.Text = tostring(captures)
	side.border.Enabled = isOwn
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
