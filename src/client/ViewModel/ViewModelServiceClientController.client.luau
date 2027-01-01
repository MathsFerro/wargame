--!strict
-- Entrada da visão em 1ª pessoa: mostra o item que está na mão e aplica o balanço dele.
-- Na 3ª pessoa o item fica escondido.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local BinocularsState = require(script.Parent.Parent.Binoculars.BinocularsState)
local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local CrouchState = require(script.Parent.Parent.Crouch.CrouchState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local MovementTracker = require(script.Parent.Parent.Camera.MovementTracker)
local ScopeOverlay = require(script.Parent.Parent.Weapon.ScopeOverlay)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelHands = require(script.Parent.ViewModelHands)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)
local WeaponSpin = require(script.Parent.Parent.Weapon.WeaponSpin)

local RENDER_STEP_NAME = "ViewModel"
-- Fora do R6 os braços não existem, e a espera não pode travar o item
local ARM_WAIT_TIMEOUT = 5

-- O que só existe enquanto o personagem está vivo
type Life = {
	character: Model,
	tracker: MovementTracker.MovementTracker,
	connections: { RBXScriptConnection },
}

local player = Players.LocalPlayer

local currentLife: Life? = nil
local scopeOverlay = ScopeOverlay.new(player:WaitForChild("PlayerGui"))

local function endLife()
	ViewModelHands.clear()
	scopeOverlay:setOpacity(0)

	local life = currentLife
	if not life then
		return
	end

	currentLife = nil
	for _, connection in life.connections do
		connection:Disconnect()
	end
	life.tracker:Destroy()
end

-- Retorna nil com as mãos vazias
local function findHeldItem(character: Model): (ViewModelConfig.Item?, Instance?)
	for _, item in ViewModelConfig.Items do
		local tool = character:FindFirstChild(item.ToolName)
		if tool then
			return item, tool
		end
	end

	return nil, nil
end

-- Só na tela do dono e na 1ª pessoa: os outros jogadores continuam vendo a Tool
local function updateToolVisibility(tool: Instance)
	local transparency = if CameraMode.isThirdPerson() then 0 else 1
	for _, descendant in tool:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = transparency
		end
	end
end

local function refreshItem(character: Model)
	local item, tool = findHeldItem(character)
	if not item or not tool then
		ViewModelHands.clear()
		return
	end

	updateToolVisibility(tool)
	ViewModelHands.show(item, character)
	if item.Aim and item.Aim.HasScope then
		scopeOverlay:setReticle(item.Aim.ScopeReticle or "Crosshair")
	end
end

local function findArmLimbs(): { [string]: boolean }
	local limbs: { [string]: boolean } = {}
	for _, item in ViewModelConfig.Items do
		for _, arm in item.Arms do
			limbs[arm.Limb] = true
		end
	end

	return limbs
end

-- Cada braço uma vez, para um que falte não somar várias esperas
local function waitForArms(character: Model)
	for limb in findArmLimbs() do
		character:WaitForChild(limb, ARM_WAIT_TIMEOUT)
	end
end

local function watchItem(character: Model): { RBXScriptConnection }
	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			refreshItem(character)
		end
	end

	return {
		-- Pode replicar depois de o item já estar na tela
		character:GetAttributeChangedSignal(VipConfig.CharacterAttribute):Connect(function()
			-- O braço comum já está certo para quem não é VIP
			if character:GetAttribute(VipConfig.CharacterAttribute) == true then
				refreshItem(character)
			end
		end),
		character.ChildAdded:Connect(onChildChanged),
		character.ChildRemoved:Connect(onChildChanged),
	}
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
	waitForArms(character)
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	local connections = watchItem(character)
	table.insert(connections, humanoid.Died:Connect(endLife))
	currentLife = {
		character = character,
		tracker = MovementTracker.new(humanoid, rootPart),
		connections = connections,
	}
	refreshItem(character)
end

local function update(deltaTime: number)
	local life = currentLife
	if not life then
		return
	end

	ViewModelHands.update(deltaTime, {
		motion = life.tracker:update(deltaTime),
		-- Olhando pelo binóculo, ele sai da tela
		isVisible = not CameraMode.isThirdPerson() and not BinocularsState.isZoomed(),
		isAiming = AimDownSightsState.isAiming(),
		isSprinting = SprintState.isSprinting(),
		isCrouching = CrouchState.isCrouching(),
		barrelSpin = WeaponSpin.getProgress(),
	})
	scopeOverlay:setOpacity(ViewModelHands.getScopeOpacity())
end

-- Sem refazer o item, para a troca de câmera não repetir o saque
local function onCameraModeChanged()
	local life = currentLife
	if not life then
		return
	end

	local _, tool = findHeldItem(life.character)
	if tool then
		updateToolVisibility(tool)
	end
end

-- Depois da câmera e do tiro, para o item usar a visão e o recuo do frame atual
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 2, update)

CameraMode.onChanged(onCameraModeChanged)
player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
