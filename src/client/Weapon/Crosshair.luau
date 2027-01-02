--!strict
-- Mira provisória no centro da tela: quatro tracinhos que abrem com o desvio do tiro, ou um
-- ponto sem arma na mão. Correndo, não há nenhum dos dois.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local COLOR = CombatHudConfig.Crosshair.Color
local ENEMY_COLOR = CombatHudConfig.Crosshair.EnemyColor
local OUTLINE_COLOR = Color3.new(0, 0, 0)
local OUTLINE_THICKNESS = 1
local LINE_THICKNESS = 2
local LINE_LENGTH = 8
local DOT_SIZE = 4
-- Do centro da tela até a ponta de dentro de cada tracinho sem desvio, em pixels. O desvio soma
-- a ele, senão em tela pequena o cone inteiro caberia no vão e nada abriria. Cresce com a tela
local MIN_GAP = 5
-- Velocidade, em pixels por segundo, do coice de cada tiro: abre uns 6 px na hora e volta. É só
-- visual e não muda a precisão
local SHOT_KICK = 800
local SPRING = { Frequency = 8, DampingRatio = 1, Manual = true }
local CENTER = Vector2.new(0.5, 0.5)
local DIRECTIONS = { -Vector2.yAxis, Vector2.yAxis, -Vector2.xAxis, Vector2.xAxis }

export type CrosshairInput = {
	isArmed: boolean,
	isSprinting: boolean,
	spreadAngle: number?, -- em graus; nil esconde os tracinhos (mirando, correndo ou com a AWM)
	fieldOfView: number, -- vertical, em graus
	isOnEnemy: boolean, -- um tiro no centro acertaria um inimigo agora
}

type Line = { frame: GuiObject, direction: Vector2 }

type State = {
	_screen: ScreenGui,
	_linesContainer: GuiObject,
	_lines: { Line },
	_dot: GuiObject,
	_gap: SpringModule.Spring<number>,
	_appliedGap: number?, -- o que já está na posição dos tracinhos
	_isOnEnemy: boolean,
}

local Crosshair = {}
Crosshair.__index = Crosshair

export type Crosshair = typeof(setmetatable({} :: State, Crosshair))

local function createMark(size: Vector2, parent: Instance): Frame
	local mark = Instance.new("Frame")
	mark.AnchorPoint = CENTER
	mark.Position = UDim2.fromScale(0.5, 0.5)
	mark.Size = UDim2.fromOffset(size.X, size.Y)
	mark.BackgroundColor3 = COLOR
	mark.BorderSizePixel = 0
	mark.Parent = parent

	local outline = Instance.new("UIStroke")
	outline.Color = OUTLINE_COLOR
	outline.Thickness = OUTLINE_THICKNESS
	outline.Parent = mark

	return mark
end

local function createLine(direction: Vector2, parent: Instance): Line
	local size = if direction.X == 0
		then Vector2.new(LINE_THICKNESS, LINE_LENGTH)
		else Vector2.new(LINE_LENGTH, LINE_THICKNESS)
	local frame = createMark(size, parent)
	-- Ancorado na ponta de dentro
	frame.AnchorPoint = CENTER - direction / 2

	return { frame = frame, direction = direction }
end

local function createDot(parent: Instance): Frame
	local dot = createMark(Vector2.one * DOT_SIZE, parent)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = dot

	return dot
end

local function createContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "Lines"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

function Crosshair.new(playerGui: Instance): Crosshair
	local screen = Instance.new("ScreenGui")
	screen.Name = "Crosshair"
	screen.ResetOnSpawn = false
	-- A tela inteira, para coincidir com o centro da câmera
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.Enabled = false
	screen.Parent = playerGui

	local root = ScreenScaleModule.createRoot(screen)
	local linesContainer = createContainer(root)
	linesContainer.Visible = false
	local lines: { Line } = {}
	for _, direction in DIRECTIONS do
		table.insert(lines, createLine(direction, linesContainer))
	end

	return setmetatable({
		_screen = screen,
		_linesContainer = linesContainer,
		_lines = lines,
		_dot = createDot(root),
		_gap = SpringModule.new(MIN_GAP, SPRING),
		_isOnEnemy = false,
	}, Crosshair)
end

-- Morto ou antes de nascer, não há mira
function Crosshair.setAlive(self: Crosshair, isAlive: boolean)
	self._screen.Enabled = isAlive
	-- Ao renascer, a abertura não parte da de antes da morte
	if not isAlive then
		self._linesContainer.Visible = false
	end
end

-- Raio, em pixels, do cone do desvio projetado na tela
local function getConeRadius(self: Crosshair, angle: number, fieldOfView: number): number
	local halfHeight = self._screen.AbsoluteSize.Y / 2

	return math.tan(math.rad(angle)) / math.tan(math.rad(fieldOfView / 2)) * halfHeight
end

local function placeLines(self: Crosshair, gap: number)
	if gap == self._appliedGap then
		return
	end

	self._appliedGap = gap
	for _, line in self._lines do
		local offset = line.direction * gap
		line.frame.Position = UDim2.new(0.5, offset.X, 0.5, offset.Y)
	end
end

local function paintLines(self: Crosshair, isOnEnemy: boolean)
	if isOnEnemy == self._isOnEnemy then
		return
	end

	self._isOnEnemy = isOnEnemy
	local color = if isOnEnemy then ENEMY_COLOR else COLOR
	for _, line in self._lines do
		line.frame.BackgroundColor3 = color
	end
end

-- Sem os tracinhos na tela, o coice é descartado ao reaparecerem
function Crosshair.kick(self: Crosshair)
	-- Com o desvio desligado, a mira tem tamanho fixo
	if WeaponConfig.Spread.IsEnabled then
		self._gap:Impulse(SHOT_KICK)
	end
end

function Crosshair.update(self: Crosshair, deltaTime: number, input: CrosshairInput)
	local angle = input.spreadAngle
	local wasShowingLines = self._linesContainer.Visible
	self._dot.Visible = not input.isArmed and not input.isSprinting
	self._linesContainer.Visible = input.isArmed and angle ~= nil
	if not input.isArmed or angle == nil then
		return
	end

	paintLines(self, input.isOnEnemy)

	-- O cone é medido em pixels da tela; dividido, continua do tamanho real dentro do contêiner
	local coneRadius = getConeRadius(self, angle, input.fieldOfView)
	local target = MIN_GAP + coneRadius / ScreenScaleModule.getScale()
	self._gap:SetTarget(target)
	if wasShowingLines then
		self._gap:Step(deltaTime)
	else
		-- Reaparecendo, já na abertura certa: a de antes de sumir não vale mais
		self._gap:SetPosition(target)
	end
	placeLines(self, self._gap:GetPosition())
end

function Crosshair.Destroy(self: Crosshair)
	self._gap:Destroy()
	self._screen:Destroy()
end

return Crosshair
