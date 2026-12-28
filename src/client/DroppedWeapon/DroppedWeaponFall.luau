--!strict
-- A queda das armas largadas, só visual. Uma única conexão anima todas, e só existe
-- enquanto houver alguma caindo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local DroppedWeaponModels = require(script.Parent.DroppedWeaponModels)

local FALL = DroppedWeaponConfig.Fall

type Falling = {
	cframe: CFrame, -- onde termina
	height: number, -- de quanto acima ela sai
	elapsed: number,
}

local falling: { [Model]: Falling } = {}
local connection: RBXScriptConnection? = nil

local DroppedWeaponFall = {}

local function disconnectWhenIdle()
	if connection and next(falling) == nil then
		connection:Disconnect()
		connection = nil
	end
end

local function update(deltaTime: number)
	for model, fall in falling do
		fall.elapsed += deltaTime
		local progress = math.min(fall.elapsed / FALL.Duration, 1)
		DroppedWeaponModels.pose(model, fall.cframe, fall.height, progress)
		if progress >= 1 then
			falling[model] = nil
		end
	end
	disconnectWhenIdle()
end

-- Obrigatório antes de devolver o modelo ao pool
function DroppedWeaponFall.stop(model: Model)
	falling[model] = nil
	disconnectWhenIdle()
end

function DroppedWeaponFall.start(model: Model, cframe: CFrame, height: number)
	falling[model] = { cframe = cframe, height = height, elapsed = 0 }
	DroppedWeaponModels.pose(model, cframe, height, 0)
	if not connection then
		connection = RunService.RenderStepped:Connect(update)
	end
end

return table.freeze(DroppedWeaponFall)
