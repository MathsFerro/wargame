--!strict
-- Marcador de acerto: quatro traços diagonais, abertos no centro da tela. Os traços aparecem
-- afastados e fecham rápido até a posição normal, sem mudar de tamanho.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local COLORS = CombatFeedbackConfig.HitColors
local SIZES = CombatFeedbackConfig.Marker
local OUTLINE_THICKNESS = 1
-- Do centro da tela até a ponta de dentro de cada traço, em pixels
local CENTER_GAP = 9
local START_GAP = 24 -- onde os traços aparecem, antes de fecharem
local DURATION = 0.15
local SPRING = { Frequency = 12, DampingRatio = 1 }
local CENTER = Vector2.new(0.5, 0.5)
local DIRECTIONS =
	{ Vector2.new(1, 1), Vector2.new(-1, 1), Vector2.new(-1, -1), Vector2.new(1, -1) }

type State = {
	_container: Frame,
	_lines: { Frame },
	_gap: SpringModule.Spring<number>,
	_hideThread: thread?, -- esconde o marcador do último acerto
}

local HitMarker = {}
HitMarker.__index = HitMarker

export type HitMarker = typeof(setmetatable({} :: State, HitMarker))

local function createLine(direction: Vector2, parent: Instance): Frame
	local line = Instance.new("Frame")
	line.AnchorPoint = CENTER
	line.Size = UDim2.fromOffset(SIZES.LineSize.X, SIZES.LineSize.Y)
	line.Rotation = math.deg(math.atan2(direction.Y, direction.X))
	line.BackgroundColor3 = COLORS.Body
	line.BorderSizePixel = 0
	line.Parent = parent

	local outline = Instance.new("UIStroke")
	outline.Color = COLORS.Outline
	outline.Thickness = OUTLINE_THICKNESS
	outline.Parent = line

	return line
end

-- O traço gira em torno do próprio centro, então é posicionado por ele
local function placeLines(lines: { Frame }, gap: number)
	for index, line in lines do
		local offset = DIRECTIONS[index].Unit * (gap + line.Size.X.Offset / 2)
		line.Position = UDim2.fromOffset(math.round(offset.X), math.round(offset.Y))
	end
end

-- A tela do pai precisa cobrir a janela inteira, para o centro coincidir com o da câmera
function HitMarker.new(parent: Instance): HitMarker
	-- Um ponto no centro da tela, de onde os traços se afastam
	local container = Instance.new("Frame")
	container.Name = "HitMarker"
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.Size = UDim2.fromOffset(0, 0)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	local lines: { Frame } = {}
	for _, direction in DIRECTIONS do
		table.insert(lines, createLine(direction, container))
	end

	placeLines(lines, CENTER_GAP)

	local gap = SpringModule.new(CENTER_GAP, SPRING)
	gap:Bind(function(value)
		placeLines(lines, value)
	end)

	return setmetatable({ _container = container, _lines = lines, _gap = gap }, HitMarker)
end

-- Um acerto novo interrompe o anterior e recomeça a animação no mesmo marcador. A eliminação
-- pinta de vermelho mesmo quando foi na cabeça, que mantém os traços maiores; o mesmo vale para
-- o azul do acerto no escudo
function HitMarker.show(
	self: HitMarker,
	isHeadshot: boolean,
	isElimination: boolean,
	hasHitShield: boolean
)
	local color = if isElimination
		then COLORS.Elimination
		elseif hasHitShield then COLORS.Shield
		elseif isHeadshot then COLORS.Headshot
		else COLORS.Body
	local size = if isHeadshot then SIZES.HeadshotLineSize else SIZES.LineSize
	for _, line in self._lines do
		line.BackgroundColor3 = color
		line.Size = UDim2.fromOffset(size.X, size.Y)
	end

	if self._hideThread then
		task.cancel(self._hideThread)
	end

	self._gap:SetPosition(START_GAP)
	self._container.Visible = true
	self._hideThread = task.delay(DURATION, function()
		self._hideThread = nil
		self._container.Visible = false
	end)
end

function HitMarker.Destroy(self: HitMarker)
	if self._hideThread then
		task.cancel(self._hideThread)
	end

	self._gap:Destroy()
	self._container:Destroy()
end

return HitMarker
