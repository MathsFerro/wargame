--!strict
-- Entrada da fumaça no client: desenha as nuvens que o server replica e cobre a tela de quem está
-- dentro de uma.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SmokeCloudView = require(script.Parent.SmokeCloudView)
local SmokeConfig = require(ReplicatedStorage.Shared.SmokeConfig)
local SmokeOverlay = require(script.Parent.SmokeOverlay)

-- Depois da câmera (inclusive a de morte), para a cobertura valer no quadro atual
local RENDER_STEP_NAME = "SmokeClouds"

local player = Players.LocalPlayer
local clouds = ReplicatedStorage:WaitForChild(SmokeConfig.FolderName)
local overlay = SmokeOverlay.new(player:WaitForChild("PlayerGui"))
local views: { [Instance]: SmokeCloudView.SmokeCloudView } = {}

local function addCloud(object: Instance)
	if not views[object] then
		views[object] = SmokeCloudView.new(object)
	end
end

local function removeCloud(object: Instance)
	local view = views[object]
	if view then
		views[object] = nil
		view:Destroy()
	end
end

local function update()
	local now = Workspace:GetServerTimeNow()
	for _, view in views do
		view:update(now)
	end
	overlay:update()
end

clouds.ChildAdded:Connect(addCloud)
clouds.ChildRemoved:Connect(removeCloud)
for _, object in clouds:GetChildren() do
	addCloud(object)
end

RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 2, update)
