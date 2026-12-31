--!strict
-- Anel de progresso com os segundos restantes sobre um slot. Não depende de imagem nem do tipo
-- de item.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local createRingSegments = require(script.Parent.Parent.Ring.createRingSegments)

type State = {
	_holder: Frame,
	_label: TextLabel,
	_segments: { Frame },
	_startedAt: number,
	_duration: number,
	-- O que está na tela, para só escrever quando mudar
	_filled: number,
	_seconds: number,
	_connection: RBXScriptConnection?,
}

local CooldownRing = {}
CooldownRing.__index = CooldownRing

export type CooldownRing = typeof(setmetatable({} :: State, CooldownRing))

-- Escurece o ícone e cobre o slot inteiro
local function createHolder(parent: Instance): Frame
	local config = InventoryConfig.Cooldown
	local holder = Instance.new("Frame")
	holder.Name = "Cooldown"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundColor3 = config.DimColor
	holder.BackgroundTransparency = config.DimTransparency
	holder.ZIndex = 3
	holder.Visible = false
	holder.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, InventoryConfig.CornerRadius)
	corner.Parent = holder

	return holder
end

local function createLabel(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.TextColor3 = InventoryConfig.TextColor
	label.TextSize = InventoryConfig.Cooldown.TextSize
	label.TextStrokeTransparency = InventoryConfig.TextStrokeTransparency
	label.Parent = parent

	return label
end

local function render(self: CooldownRing)
	local elapsed = os.clock() - self._startedAt
	local filled = math.floor(math.clamp(elapsed / self._duration, 0, 1) * #self._segments)
	if filled ~= self._filled then
		self._filled = filled
		for index, segment in self._segments do
			segment.Visible = index <= filled
		end
	end

	-- Quem encerra é o dono do anel; até lá não se mostra "0s"
	local seconds = math.max(1, math.ceil(self._duration - elapsed))
	if seconds ~= self._seconds then
		self._seconds = seconds
		self._label.Text = `{seconds}s`
	end
end

function CooldownRing.new(parent: Instance): CooldownRing
	local holder = createHolder(parent)

	return setmetatable({
		_holder = holder,
		_segments = createRingSegments(holder, InventoryConfig.Cooldown),
		_label = createLabel(holder),
		_startedAt = 0,
		_duration = 0,
		-- Valores impossíveis: a primeira contagem sempre escreve
		_filled = -1,
		_seconds = -1,
		_connection = nil :: RBXScriptConnection?,
	}, CooldownRing)
end

-- startedAt em os.clock(); repetir a mesma contagem não a reinicia
function CooldownRing.start(self: CooldownRing, startedAt: number, duration: number)
	self._startedAt = startedAt
	self._duration = duration
	render(self)
	self._holder.Visible = true

	if not self._connection then
		self._connection = RunService.RenderStepped:Connect(function()
			render(self)
		end)
	end
end

function CooldownRing.stop(self: CooldownRing)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self._holder.Visible = false
end

function CooldownRing.Destroy(self: CooldownRing)
	self:stop()
	self._holder:Destroy()
end

return CooldownRing
