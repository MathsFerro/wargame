--!strict
-- Câmera aérea que gira devagar sobre o mapa, mostrando a partida em andamento enquanto o jogador
-- não tem personagem: na escolha de time, no loadout da entrada e no de uma partida nova.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local RENDER_STEP_NAME = "OverviewCamera"
-- Depois das outras câmeras, inclusive a de morte, que sobra quando o corpo é recolhido
local RENDER_PRIORITY = Enum.RenderPriority.Camera.Value + 4

local config = TeamConfig.OverviewCamera
local player = Players.LocalPlayer

local OverviewCamera = {}

local function update()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local angle = os.clock() / config.LapDuration * math.pi * 2
	local position = Vector3.new(
		math.cos(angle) * config.Radius.X,
		config.Height,
		math.sin(angle) * config.Radius.Y
	)

	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(position, config.LookAt)
end

local function start()
	RunService:BindToRenderStep(RENDER_STEP_NAME, RENDER_PRIORITY, update)
end

local function stop()
	RunService:UnbindFromRenderStep(RENDER_STEP_NAME)

	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Custom
	end
end

-- Chamado uma vez, pela entrada dos times
function OverviewCamera.observe()
	player.CharacterAdded:Connect(stop)
	player.CharacterRemoving:Connect(start)
	if not player.Character then
		start()
	end
end

return table.freeze(OverviewCamera)
