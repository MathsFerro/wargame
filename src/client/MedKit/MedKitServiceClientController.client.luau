--!strict
-- Entrada da caixa médica no client: desenha as caixas do mapa, solta os "+", mostra a cura e toca os sons.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GraphicsQuality = require(script.Parent.Parent.Settings.GraphicsQuality)
local HealVignette = require(script.Parent.HealVignette)
local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local MedKitServiceClient = require(script.Parent.MedKitServiceClient)
local MedKitSounds = require(script.Parent.MedKitSounds)
local MedKitView = require(script.Parent.MedKitView)
local PlusSigns = require(script.Parent.PlusSigns)

local PLUS = MedKitConfig.Plus

local player = Players.LocalPlayer
local vignette = HealVignette.new(player:WaitForChild("PlayerGui"))
local views: { [Instance]: MedKitView.MedKitView } = {}
local random = Random.new()
local timeSinceEmit = 0

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "MedKitEffects"
effectsFolder.Parent = workspace

local function addMedKit(model: Instance)
	if model:IsA("Model") and not views[model] then
		views[model] = MedKitView.new(model, effectsFolder)
	end
end

local function removeMedKit(model: Instance)
	local view = views[model]
	if view then
		views[model] = nil
		view:Destroy()
	end
end

local function emitAround(center: Vector3)
	local camera = workspace.CurrentCamera
	if not camera or (camera.CFrame.Position - center).Magnitude > PLUS.MaxDistance then
		return
	end

	-- A raiz quadrada espalha os sinais por igual no círculo
	local distance = math.sqrt(random:NextNumber()) * MedKitConfig.Radius * PLUS.Spread
	local angle = random:NextNumber(0, math.pi * 2)
	PlusSigns.emit(center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance)
end

local function onStep(deltaTime: number)
	PlusSigns.step(deltaTime)

	timeSinceEmit += deltaTime
	if timeSinceEmit < PLUS.Interval then
		return
	end
	timeSinceEmit = 0
	if GraphicsQuality.isLow() then
		return
	end

	for _, view in views do
		local center = view:getAreaCenter()
		if center then
			emitAround(center)
		end
	end
end

player:GetPropertyChangedSignal("Team"):Connect(function()
	for _, view in views do
		view:refresh()
	end
end)

CollectionService:GetInstanceAddedSignal(MedKitConfig.Tag):Connect(addMedKit)
CollectionService:GetInstanceRemovedSignal(MedKitConfig.Tag):Connect(removeMedKit)
for _, model in CollectionService:GetTagged(MedKitConfig.Tag) do
	addMedKit(model)
end

MedKitServiceClient.onHealed(function()
	vignette:flash()
	MedKitSounds.playHeal()
end)

MedKitServiceClient.onDeployed(MedKitSounds.playDeploy)
MedKitServiceClient.onDestroyed(MedKitSounds.playDestroy)

RunService.Heartbeat:Connect(onStep)
