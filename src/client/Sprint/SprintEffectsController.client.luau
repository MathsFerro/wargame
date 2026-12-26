--!strict
-- Entrada dos efeitos de corrida: aumenta o campo de visão e mostra o vento enquanto se corre.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FieldOfView = require(script.Parent.Parent.Camera.FieldOfView)
local SpeedLines = require(script.Parent.SpeedLines)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local SprintEffectConfig = require(ReplicatedStorage.Shared.SprintEffectConfig)
local SprintState = require(script.Parent.SprintState)

local RENDER_STEP_NAME = "SprintEffects"

local player = Players.LocalPlayer
local speedLines = SpeedLines.new(player:WaitForChild("PlayerGui"))
local intensity = SpringModule.new(0, {
	Frequency = SprintEffectConfig.Spring.Frequency,
	DampingRatio = SprintEffectConfig.Spring.DampingRatio,
	Manual = true,
})

local target = 0

local function update(deltaTime: number)
	local newTarget = if SprintState.isSprinting() then 1 else 0
	if newTarget ~= target then
		target = newTarget
		intensity:SetTarget(target)
	end
	intensity:Step(deltaTime)

	-- Interromper no meio do movimento pode fazer a mola passar um pouco das pontas
	local value = math.clamp(intensity:GetPosition(), 0, 1)
	FieldOfView.setOffset("Sprint", SprintEffectConfig.FieldOfViewBoost * value)
	speedLines:update(deltaTime, value)
end

RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 3, update)
