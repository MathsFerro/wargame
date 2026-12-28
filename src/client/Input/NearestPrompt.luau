--!strict
-- Liga, entre os prompts ao alcance que dividem a mesma tecla, só o mais próximo do personagem.
-- Sozinho, o Roblox escolhe pela direção da câmera.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PromptConfig = require(ReplicatedStorage.Shared.PromptConfig)

local player = Players.LocalPlayer

-- true para quem o dono quer ligado
local wanted: { [ProximityPrompt]: boolean } = {}
-- Reaproveitadas a cada escolha, para não criar tabelas
local inRange: { [ProximityPrompt]: true } = {}
local nearest: { [Enum.KeyCode]: ProximityPrompt } = {}
local nearestDistance: { [Enum.KeyCode]: number } = {}
local elapsed = 0

local NearestPrompt = {}

-- nil fora do alcance ou sem personagem
local function measure(prompt: ProximityPrompt, root: Instance?): number?
	local attachment = prompt.Parent
	if
		not root
		or not root:IsA("BasePart")
		or not attachment
		or not attachment:IsA("Attachment")
	then
		return nil
	end

	local distance = (attachment.WorldPosition - root.Position).Magnitude

	return if distance <= prompt.MaxActivationDistance then distance else nil
end

local function update()
	if next(wanted) == nil then
		return
	end

	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil

	table.clear(inRange)
	table.clear(nearest)
	table.clear(nearestDistance)
	for prompt, isWanted in wanted do
		local distance = measure(prompt, root)
		if not distance then
			continue
		end

		inRange[prompt] = true
		local key = prompt.KeyboardKeyCode
		if isWanted and distance < (nearestDistance[key] or math.huge) then
			nearest[key] = prompt
			nearestDistance[key] = distance
		end
	end

	for prompt, isWanted in wanted do
		local isBeaten = inRange[prompt] and nearest[prompt.KeyboardKeyCode] ~= prompt
		prompt.Enabled = isWanted and not isBeaten
	end
end

function NearestPrompt.set(prompt: ProximityPrompt, isWanted: boolean)
	wanted[prompt] = isWanted
	update()
end

function NearestPrompt.remove(prompt: ProximityPrompt)
	wanted[prompt] = nil
end

RunService.Heartbeat:Connect(function(deltaTime)
	elapsed += deltaTime
	if elapsed < PromptConfig.NearestUpdateInterval then
		return
	end

	elapsed = 0
	update()
end)

return table.freeze(NearestPrompt)
