--!strict
-- Vinheta vermelha de quem foi atingido: brilha nas bordas, mais forte com mais dano, e some.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local createScreenEdges = require(script.Parent.createScreenEdges)

local CONFIG = CombatFeedbackConfig.Vignette

type State = {
	_container: Frame,
	_strength: SpringModule.Spring<number>,
}

local DamageVignette = {}
DamageVignette.__index = DamageVignette

export type DamageVignette = typeof(setmetatable({} :: State, DamageVignette))

-- A tela do pai precisa cobrir a janela inteira
function DamageVignette.new(parent: Instance): DamageVignette
	local container = Instance.new("Frame")
	container.Name = "DamageVignette"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	local edges = createScreenEdges(container, CONFIG.Color, CONFIG.EdgeSize)

	local strength = SpringModule.new(0, CONFIG.Spring)
	strength:Bind(function(value)
		for _, frame in edges do
			frame.BackgroundTransparency = 1 - (1 - CONFIG.EdgeTransparency) * value
		end
	end)

	return setmetatable({ _container = container, _strength = strength }, DamageVignette)
end

-- Um golpe fraco logo depois de um forte não apaga o que ainda está na tela
function DamageVignette.flash(self: DamageVignette, damage: number)
	local strength = math.clamp(damage / CONFIG.FullDamage, CONFIG.MinStrength, 1)
	local current = if self._container.Visible then self._strength:GetPosition() else 0

	self._container.Visible = true
	self._strength:SetPosition(math.max(strength, current))
	self._strength:SetTarget(0)
end

function DamageVignette.clear(self: DamageVignette)
	self._container.Visible = false
end

function DamageVignette.Destroy(self: DamageVignette)
	self._strength:Destroy()
	self._container:Destroy()
end

return DamageVignette
