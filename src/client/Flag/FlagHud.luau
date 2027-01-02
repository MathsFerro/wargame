--!strict
-- Placar de capturas no topo da tela: o próprio time à esquerda, o adversário à direita e o
-- cronômetro da partida no meio, com a legenda do modo embaixo. O próprio time ganha um contorno.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local HudBox = require(script.Parent.Parent.Hud.HudBox)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local HUD = FlagConfig.Hud
local box = UiConfig.HudBox

local WIDTH = box.Width * 2 + HUD.TimerWidth + box.Gap * 2
local LEFT_X = 0
local RIGHT_X = WIDTH - box.Width

type Side = { frame: Frame, number: TextLabel, border: UIStroke }

type State = {
	_screen: ScreenGui,
	_sides: { [string]: Side },
	_timer: TextLabel,
	_connections: { RBXScriptConnection },
}

local FlagHud = {}
FlagHud.__index = FlagHud

export type FlagHud = typeof(setmetatable({} :: State, FlagHud))

local function createSide(color: Color3, parent: Instance): Side
	local frame = HudBox.createBox(parent, LEFT_X, box.Width, color:Lerp(Color3.new(), box.Shade))

	local border = Instance.new("UIStroke")
	border.Color = HUD.OwnBorderColor
	border.Thickness = HUD.OwnBorderThickness
	border.LineJoinMode = Enum.LineJoinMode.Miter
	border.Enabled = false
	border.Parent = frame

	return {
		frame = frame,
		number = HudBox.createText(frame, box.NumberTextSize),
		border = border,
	}
end

-- A escala própria combinada com a do HUD
local function getContainerScale(screenHeight: number): number
	return ScreenScaleModule.combine(
		math.clamp(screenHeight / HUD.ReferenceHeight, 1, HUD.MaxScale)
	)
end

-- A folga do topo acompanha só a escala do HUD
local function getTop(): number
	return box.Top * ScreenScaleModule.getScale()
end

-- Do topo da tela até o fim da legenda, em pixels de tela, para outra tela não ficar sob o placar
function FlagHud.getBottom(screenHeight: number): number
	return getTop() + (box.Height + box.CaptionHeight) * getContainerScale(screenHeight)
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

	local timer = HudBox.createText(
		HudBox.createBox(container, box.Width + box.Gap, HUD.TimerWidth, box.Color),
		box.NumberTextSize
	)

	-- Mais larga que as caixas: centralizada nelas, passa dos dois lados
	local caption = HudBox.createCaption(container, WIDTH)
	caption.Text = (HUD.Caption:gsub("{limit}", tostring(MatchConfig.CaptureLimit)))

	local sides: { [string]: Side } = {}
	for _, settings in TeamConfig.Teams do
		sides[settings.Name] = createSide(settings.HighlightColor, container)
	end

	local function applyScale()
		scale.Scale = getContainerScale(screen.AbsoluteSize.Y)
		container.Position = UDim2.new(0.5, 0, 0, getTop())
	end
	screen.Parent = playerGui
	local connections = {
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyScale),
		ScreenScaleModule.observe(applyScale),
	}

	local self = setmetatable({
		_screen = screen,
		_sides = sides,
		_timer = timer,
		_connections = connections,
	}, FlagHud)
	self:setOwnTeam(nil)

	return self
end

-- Sem time, vale a ordem do TeamConfig e nenhum lado ganha contorno
function FlagHud.setOwnTeam(self: FlagHud, ownTeam: string?)
	local leftTeam = ownTeam or TeamConfig.Teams[1].Name
	for teamName, side in self._sides do
		side.frame.Position = UDim2.fromOffset(if teamName == leftTeam then LEFT_X else RIGHT_X, 0)
		side.border.Enabled = teamName == ownTeam
	end
end

function FlagHud.setCaptures(self: FlagHud, teamName: string, captures: number)
	self._sides[teamName].number.Text = tostring(captures)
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
