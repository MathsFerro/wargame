--!strict
-- Riscos de vento nas bordas da tela, apontados para o centro. Os Frames são criados uma vez e
-- reaproveitados.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SprintEffectConfig = require(ReplicatedStorage.Shared.SprintEffectConfig)

local settings = SprintEffectConfig.Wind

-- Abaixo disso os riscos não aparecem
local MIN_INTENSITY = 0.01

type Line = {
	frame: Frame,
	angle: number,
	startRadius: number,
	length: number,
	lifetime: number,
	age: number,
}

type State = {
	_screen: ScreenGui,
	_lines: { Line },
	_random: Random,
}

local SpeedLines = {}
SpeedLines.__index = SpeedLines

export type SpeedLines = typeof(setmetatable({} :: State, SpeedLines))

local function createFrame(parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = settings.Color
	frame.BorderSizePixel = 0
	frame.Parent = parent

	-- Pontas sumindo, para parecer um sopro e não uma barra
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = frame

	return frame
end

local function respawn(line: Line, random: Random)
	line.angle = random:NextNumber(0, 2 * math.pi)
	line.startRadius = random:NextNumber(settings.MinStartRadius, settings.MaxStartRadius)
	line.length = random:NextNumber(settings.MinLength, settings.MaxLength)
	line.lifetime = random:NextNumber(settings.MinLifetime, settings.MaxLifetime)
	line.age = 0
end

local function draw(line: Line, screenSize: Vector2, intensity: number)
	local progress = line.age / line.lifetime
	local radius = line.startRadius + settings.Travel * progress
	-- Em elipse, para os riscos acompanharem o formato da tela deitada
	local offset = Vector2.new(math.cos(line.angle), math.sin(line.angle))
		* (screenSize / 2)
		* radius
	local position = screenSize / 2 + offset
	-- Aparece e some ao longo da vida
	local opacity = (1 - settings.MinTransparency) * math.sin(progress * math.pi) * intensity

	line.frame.Position = UDim2.fromOffset(position.X, position.Y)
	line.frame.Size = UDim2.fromOffset(line.length * screenSize.Magnitude / 2, settings.Thickness)
	line.frame.Rotation = math.deg(math.atan2(offset.Y, offset.X))
	line.frame.BackgroundTransparency = 1 - opacity
end

function SpeedLines.new(playerGui: Instance): SpeedLines
	local screen = Instance.new("ScreenGui")
	screen.Name = "SpeedLines"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.DisplayOrder = -1 -- atrás do HUD e dos botões
	screen.Enabled = false
	screen.Parent = playerGui

	local random = Random.new()
	local lines: { Line } = {}
	for _ = 1, settings.LineCount do
		local line: Line = {
			frame = createFrame(screen),
			angle = 0,
			startRadius = 0,
			length = 0,
			lifetime = 0,
			age = 0,
		}
		respawn(line, random)
		-- Idades diferentes, para os riscos não piscarem juntos
		line.age = random:NextNumber(0, line.lifetime)
		table.insert(lines, line)
	end

	return setmetatable({ _screen = screen, _lines = lines, _random = random }, SpeedLines)
end

-- intensity vai de 0 (sem vento) a 1
function SpeedLines.update(self: SpeedLines, deltaTime: number, intensity: number)
	local isVisible = intensity > MIN_INTENSITY
	self._screen.Enabled = isVisible
	if not isVisible then
		return
	end

	local screenSize = self._screen.AbsoluteSize
	for _, line in self._lines do
		line.age += deltaTime
		if line.age >= line.lifetime then
			respawn(line, self._random)
		end
		draw(line, screenSize, intensity)
	end
end

function SpeedLines.Destroy(self: SpeedLines)
	self._screen:Destroy()
end

return SpeedLines
