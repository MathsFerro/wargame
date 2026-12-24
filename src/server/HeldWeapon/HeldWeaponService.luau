--!strict
-- Pistola provisória na mão direita de cada personagem, para os outros verem. Só visual.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local MODEL_NAME = "HeldPistol"
local GRIP_PART_NAME = "Grip"
local LIMB_WAIT_TIMEOUT = 5
-- A mão no braço R6, na mesma orientação em que o Roblox segura uma Tool
local HAND_OFFSET = CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(-90), 0, 0)

type PlayerState = {
	characterConnection: RBXScriptConnection?,
	itemConnections: { RBXScriptConnection },
}

local states: { [Player]: PlayerState } = {}

local HeldWeaponService = {}

local function findGripPosition(parts: { ViewModelConfig.PartSpec }): Vector3
	for _, spec in parts do
		if spec.Name == GRIP_PART_NAME then
			return spec.Offset.Position
		end
	end

	return Vector3.zero
end

-- Fora dos raios e sem peso, para não interceptar tiros nem atrapalhar o movimento
local function createPart(spec: ViewModelConfig.PartSpec): Part
	local part = Instance.new("Part")
	part.Name = spec.Name
	part.Size = spec.Size
	part.Color = spec.Color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CastShadow = false

	return part
end

local function createPistol(hand: BasePart): Model
	local model = Instance.new("Model")
	model.Name = MODEL_NAME

	local parts = ViewModelConfig.Items.Pistol.Parts
	local pivot = HAND_OFFSET * CFrame.new(-findGripPosition(parts))
	for _, spec in parts do
		local part = createPart(spec)
		local weld = Instance.new("Weld")
		weld.Part0 = hand
		weld.Part1 = part
		weld.C0 = pivot * spec.Offset
		weld.Parent = part
		part.Parent = model
	end

	return model
end

local function setHidden(model: Model, isHidden: boolean)
	for _, child in model:GetChildren() do
		if child:IsA("BasePart") then
			child.Transparency = if isHidden then 1 else 0
		end
	end
end

local function disconnectItems(state: PlayerState)
	for _, connection in state.itemConnections do
		connection:Disconnect()
	end
	table.clear(state.itemConnections)
end

-- Com a pá na mão, a pistola fica guardada
local function watchStowing(state: PlayerState, character: Model, pistol: Model)
	local function refresh(child: Instance)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		-- O corpo de quem morreu já foi escondido e não pode reaparecer
		if child.Name ~= ShovelConfig.ToolName or not humanoid or humanoid.Health <= 0 then
			return
		end

		setHidden(pistol, character:FindFirstChild(ShovelConfig.ToolName) ~= nil)
	end

	table.insert(state.itemConnections, character.ChildAdded:Connect(refresh))
	table.insert(state.itemConnections, character.ChildRemoved:Connect(refresh))
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	disconnectItems(state)

	local hand = character:WaitForChild("Right Arm", LIMB_WAIT_TIMEOUT)
	-- O jogador pode ter saído ou renascido durante a espera
	if states[player] ~= state or player.Character ~= character then
		return
	end

	if not hand or not hand:IsA("BasePart") then
		warn(`[HeldWeapon] personagem de {player.Name} sem "Right Arm"; o avatar precisa ser R6`)
		return
	end

	local pistol = createPistol(hand)
	setHidden(pistol, character:FindFirstChild(ShovelConfig.ToolName) ~= nil)
	pistol.Parent = character
	watchStowing(state, character, pistol)
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = { itemConnections = {} }
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, state, character)
	end)

	if player.Character then
		task.spawn(onCharacterAdded, player, state, player.Character)
	end
end

local function removePlayer(player: Player)
	local state = states[player]
	if not state then
		return
	end

	states[player] = nil
	disconnectItems(state)
	if state.characterConnection then
		state.characterConnection:Disconnect()
	end
end

function HeldWeaponService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(HeldWeaponService)
