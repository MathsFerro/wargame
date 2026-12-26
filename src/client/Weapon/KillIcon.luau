--!strict
-- Caveirinha que confirma uma eliminação, abaixo da mira. Desenhada por código: aparece grande,
-- assenta no tamanho normal e encolhe até sumir.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local CONFIG = CombatHudConfig.KillIcon
local CENTER = Vector2.new(0.5, 0.5)

-- Retângulo em pixels, medido do centro do ícone. roundness 1 vira círculo ou pílula
type Shape = { x: number, y: number, width: number, height: number, roundness: number }

local BONES: { Shape } = {
	{ x = 0, y = -4, width = 30, height = 26, roundness = 1 }, -- crânio
	{ x = 0, y = 9, width = 18, height = 12, roundness = 0.4 }, -- mandíbula
}
local DETAILS: { Shape } = {
	{ x = -7, y = -3, width = 9, height = 9, roundness = 1 }, -- olhos
	{ x = 7, y = -3, width = 9, height = 9, roundness = 1 },
	{ x = 0, y = 4, width = 4, height = 5, roundness = 1 }, -- nariz
	{ x = -3, y = 12, width = 2, height = 6, roundness = 0 }, -- vãos entre os dentes
	{ x = 3, y = 12, width = 2, height = 6, roundness = 0 },
}

type State = {
	_container: Frame,
	_scale: SpringModule.Spring<number>,
	_showCount: number,
}

local KillIcon = {}
KillIcon.__index = KillIcon

export type KillIcon = typeof(setmetatable({} :: State, KillIcon))

local function createShape(shape: Shape, color: Color3, zIndex: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = CENTER
	frame.Position = UDim2.fromOffset(shape.x, shape.y)
	frame.Size = UDim2.fromOffset(shape.width, shape.height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(shape.roundness / 2, 0)
	corner.Parent = frame

	return frame
end

-- O contorno fica em uma camada atrás, para não riscar a junção do crânio com a mandíbula
local function createSkull(parent: Instance)
	for _, shape in BONES do
		local outline = createShape(shape, CONFIG.OutlineColor, 1, parent)
		local stroke = Instance.new("UIStroke")
		stroke.Color = CONFIG.OutlineColor
		stroke.Thickness = CONFIG.OutlineThickness
		stroke.Parent = outline

		createShape(shape, CONFIG.Color, 2, parent)
	end

	for _, shape in DETAILS do
		createShape(shape, CONFIG.DetailColor, 3, parent)
	end
end

-- A tela do pai precisa cobrir a janela inteira, para o centro coincidir com o da mira
function KillIcon.new(parent: Instance): KillIcon
	-- Um ponto, para a escala crescer a partir do meio do ícone
	local container = Instance.new("Frame")
	container.Name = "KillIcon"
	container.Position = UDim2.new(0.5, 0, 0.5, CONFIG.OffsetY)
	container.Size = UDim2.fromOffset(0, 0)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	createSkull(container)

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = container

	local scale = SpringModule.new(1, CONFIG.Spring)
	scale:Bind(function(value)
		-- A mola ultrapassa o zero ao encolher
		uiScale.Scale = math.max(value, 0)
	end)

	return setmetatable({ _container = container, _scale = scale, _showCount = 0 }, KillIcon)
end

function KillIcon.show(self: KillIcon)
	self._showCount += 1
	local current = self._showCount
	self._scale:SetPosition(CONFIG.StartScale)
	self._scale:SetTarget(1)
	self._container.Visible = true

	-- Uma eliminação mais nova recomeça a contagem
	task.delay(CONFIG.Duration, function()
		if self._showCount ~= current then
			return
		end

		self._scale:SetTarget(0)
		task.wait(CONFIG.ExitDuration)
		if self._showCount == current then
			self._container.Visible = false
		end
	end)
end

function KillIcon.hide(self: KillIcon)
	self._showCount += 1
	self._container.Visible = false
end

function KillIcon.Destroy(self: KillIcon)
	self:hide()
	self._scale:Destroy()
	self._container:Destroy()
end

return KillIcon
