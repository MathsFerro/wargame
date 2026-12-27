--!strict
-- Vida do jogador: o coração e, à direita, a porcentagem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local HudRowConfig = require(ReplicatedStorage.Shared.HudRowConfig)
local HealthHudLayout = require(script.Parent.HealthHudLayout)
local HudRow = require(script.Parent.Parent.Hud.HudRow)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local CONFIG = HealthConfig.Hud
-- Sobra da divisão em ponto flutuante, para 30 de 100 não virar 31%
local ROUNDING_TOLERANCE = 1e-6

type State = {
	_screen: ScreenGui,
	_number: TextLabel,
	_place: () -> (),
	_connections: { RBXScriptConnection },
}

local HealthHud = {}
HealthHud.__index = HealthHud

export type HealthHud = typeof(setmetatable({} :: State, HealthHud))

local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "Container"
	container.AnchorPoint = Vector2.new(0, 1)
	container.Size = UDim2.fromOffset(HudRow.WIDTH, HudRowConfig.IconSize)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

local function createIcon(parent: Instance)
	local icon = Instance.new("ImageLabel")
	icon.Name = "Heart"
	icon.Size = UDim2.fromOffset(HudRowConfig.IconSize, HudRowConfig.IconSize)
	icon.BackgroundTransparency = 1
	icon.Image = CONFIG.Icon
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = parent
end

local function createNumber(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Number"
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.fromScale(1, 0)
	label.Size = UDim2.new(0, HudRowConfig.TextWidth, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = HudRowConfig.TextSize
	label.TextStrokeTransparency = CONFIG.TextStrokeTransparency
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent

	return label
end

local function watchPlacement(
	screen: ScreenGui,
	container: Frame
): (() -> (), { RBXScriptConnection })
	local isTouch = false

	local function place()
		local bottomOffset = HealthHudLayout.computeBottomOffset(isTouch, screen.AbsoluteSize)
		container.Position = UDim2.new(0, CONFIG.LeftMargin, 1, -bottomOffset)
	end

	local connections = {
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place),
		TouchInput.observe(function(value: boolean)
			isTouch = value
			place()
		end),
	}

	return place, connections
end

function HealthHud.new(playerGui: Instance): HealthHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "Health"
	screen.ResetOnSpawn = false
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local container = createContainer(screen)
	createIcon(container)
	local number = createNumber(container)
	local place, connections = watchPlacement(screen, container)

	return setmetatable({
		_screen = screen,
		_number = number,
		_place = place,
		_connections = connections,
	}, HealthHud)
end

function HealthHud.setHealth(self: HealthHud, health: number, maxHealth: number)
	local fraction = if maxHealth > 0 then math.clamp(health / maxHealth, 0, 1) else 0

	-- Arredonda para cima, para quem está vivo nunca ler 0%
	self._number.Text = `{math.ceil(fraction * 100 - ROUNDING_TOLERANCE)}%`
	self._number.TextColor3 = if fraction <= CONFIG.LowFraction
		then CONFIG.LowTextColor
		else CONFIG.TextColor
end

function HealthHud.setVisible(self: HealthHud, isVisible: boolean)
	self._screen.Enabled = isVisible
	-- A tela desligada pode não ter avisado a última mudança de tamanho
	if isVisible then
		self._place()
	end
end

function HealthHud.Destroy(self: HealthHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return HealthHud
