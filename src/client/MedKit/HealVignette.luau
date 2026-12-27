--!strict
-- Brilho verde clarinho na parte de baixo da tela a cada cura da caixa médica.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local CONFIG = MedKitConfig.Vignette

type State = {
	_screen: ScreenGui,
	_strength: SpringModule.Spring<number>,
}

local HealVignette = {}
HealVignette.__index = HealVignette

export type HealVignette = typeof(setmetatable({} :: State, HealVignette))

local function createEdge(parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.Position = UDim2.fromScale(0, 1)
	frame.Size = UDim2.fromScale(1, CONFIG.EdgeSize)
	frame.BackgroundColor3 = CONFIG.Color
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = parent

	-- Opaco na borda de baixo, sumindo para cima
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = -90
	gradient.Transparency = NumberSequence.new(0, 1)
	gradient.Parent = frame

	return frame
end

function HealVignette.new(playerGui: Instance): HealVignette
	local screen = Instance.new("ScreenGui")
	screen.Name = "HealFeedback"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.DisplayOrder = -1 -- atrás do HUD
	screen.Parent = playerGui

	local edge = createEdge(screen)
	local strength = SpringModule.new(0, CONFIG.Spring)
	strength:Bind(function(value)
		edge.BackgroundTransparency = 1 - (1 - CONFIG.EdgeTransparency) * value
	end)

	return setmetatable({ _screen = screen, _strength = strength }, HealVignette)
end

function HealVignette.flash(self: HealVignette)
	self._strength:SetPosition(1)
	self._strength:SetTarget(0)
end

function HealVignette.Destroy(self: HealVignette)
	self._strength:Destroy()
	self._screen:Destroy()
end

return HealVignette
