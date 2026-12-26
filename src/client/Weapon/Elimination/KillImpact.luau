--!strict
-- Impacto de uma eliminação: um anel se abre a partir da mira e as bordas da tela brilham. Não
-- mexe na câmera, que define a direção do tiro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local createScreenEdges = require(script.Parent.Parent.Parent.CombatFeedback.createScreenEdges)

local CONFIG = CombatHudConfig.KillImpact

type State = {
	_container: Frame,
	_strength: SpringModule.Spring<number>,
}

local KillImpact = {}
KillImpact.__index = KillImpact

export type KillImpact = typeof(setmetatable({} :: State, KillImpact))

local function createRing(parent: Instance): (Frame, UIStroke)
	local ring = Instance.new("Frame")
	ring.Name = "Ring"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.BackgroundTransparency = 1
	ring.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = ring

	local stroke = Instance.new("UIStroke")
	stroke.Color = CONFIG.Color
	stroke.Parent = ring

	return ring, stroke
end

-- A tela do pai precisa cobrir a janela inteira
function KillImpact.new(parent: Instance): KillImpact
	local container = Instance.new("Frame")
	container.Name = "KillImpact"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	local edges = createScreenEdges(container, CONFIG.Color, CONFIG.EdgeSize)
	local ring, stroke = createRing(container)

	-- 1 no instante do impacto, 0 quando acaba
	local strength = SpringModule.new(0, CONFIG.Spring)
	strength:Bind(function(value)
		local size = CONFIG.RingEndSize + (CONFIG.RingStartSize - CONFIG.RingEndSize) * value
		ring.Size = UDim2.fromOffset(size, size)
		stroke.Thickness = CONFIG.RingThickness * value
		stroke.Transparency = 1 - value
		for _, frame in edges do
			frame.BackgroundTransparency = 1 - (1 - CONFIG.EdgeTransparency) * value
		end
	end)

	return setmetatable({ _container = container, _strength = strength }, KillImpact)
end

function KillImpact.play(self: KillImpact)
	self._container.Visible = true
	self._strength:SetPosition(1)
	self._strength:SetTarget(0)
end

function KillImpact.hide(self: KillImpact)
	self._container.Visible = false
end

function KillImpact.Destroy(self: KillImpact)
	self._strength:Destroy()
	self._container:Destroy()
end

return KillImpact
