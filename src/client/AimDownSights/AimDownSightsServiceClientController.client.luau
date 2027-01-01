--!strict
-- Entrada da mira pela arma: botão direito, botão Aim e o que desfaz a mira.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimDownSightsServiceClient = require(script.Parent.AimDownSightsServiceClient)
local AimDownSightsState = require(script.Parent.AimDownSightsState)
local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponServiceClient = require(script.Parent.Parent.Weapon.WeaponServiceClient)

-- O que só existe enquanto o personagem está vivo
type Life = {
	character: Model,
	connections: { RBXScriptConnection },
}

local player = Players.LocalPlayer

local currentLife: Life? = nil
local isMouseHeld = false
local isToggled = false
local reloadingWeapons: { [string]: boolean } = {}

-- Retorna o campo de visão da mira, ou nil se não der para mirar agora
local function findAimFieldOfView(): number?
	local life = currentLife
	local isBlocked = ActionLock.isLocked() or LadderState.isClimbing()
	if not life or CameraMode.isThirdPerson() or isBlocked then
		return nil
	end

	local weapon = HeldItemModule.findWeapon(life.character)
	-- AimWalkSpeed é o que diz se a arma mira, a mesma regra do server
	if not weapon or not weapon.AimWalkSpeed or reloadingWeapons[weapon.Id] then
		return nil
	end

	local item = ViewModelConfig.Items[weapon.Id]
	local aim = if item then item.Aim else nil

	return if aim then aim.FieldOfView else nil
end

local function refresh()
	local fieldOfView = if isMouseHeld or isToggled then findAimFieldOfView() else nil
	local isAiming = fieldOfView ~= nil
	if isAiming == AimDownSightsState.isAiming() then
		return
	end

	AimDownSightsState.setAiming(isAiming)
	AimDownSightsServiceClient.setAiming(isAiming)
	if isAiming then
		SprintState.interrupt()
	end
end

-- Desfaz a mira de vez: para voltar, é preciso pedir de novo
local function cancel()
	isMouseHeld = false
	isToggled = false
	refresh()
end

local function toggle()
	if not isToggled and not findAimFieldOfView() then
		return
	end

	isToggled = not isToggled
	refresh()
end

local function endLife()
	local life = currentLife
	if life then
		currentLife = nil
		for _, connection in life.connections do
			connection:Disconnect()
		end
	end

	cancel()
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			cancel()
		end
	end

	currentLife = {
		character = character,
		connections = {
			character.ChildAdded:Connect(onChildChanged),
			character.ChildRemoved:Connect(onChildChanged),
			humanoid.Died:Connect(endLife),
		},
	}
end

-- Na recarga, o botão direito segurado volta a mirar no fim dela; o botão Aim fica desligado
local function onAmmoChanged(weaponId: string, _ammo: number, isReloading: boolean)
	reloadingWeapons[weaponId] = isReloading

	local life = currentLife
	local weapon = if life then HeldItemModule.findWeapon(life.character) else nil
	if isReloading and weapon and weapon.Id == weaponId then
		isToggled = false
	end

	refresh()
end

UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed or ActionLock.isLocked() or LadderState.isClimbing() then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isMouseHeld = true
		refresh()
	end
end)

-- Sem filtrar isGameProcessed: o botão pode ser solto sobre qualquer elemento
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isMouseHeld = false
		refresh()
	end
end)

UserInputService.WindowFocusReleased:Connect(cancel)
CameraMode.onChanged(cancel)
ActionLock.onLocked(cancel)
LadderState.onChanged(function()
	if LadderState.isClimbing() then
		cancel()
	end
end)
AimDownSightsState.onToggleRequested(toggle)
AimDownSightsState.onCancelRequested(cancel)
WeaponServiceClient.onAmmoChanged(onAmmoChanged)

-- Sem toque o botão Aim some, e a mira ligada por ele não teria como ser desligada
TouchInput.observe(function(isTouch)
	if not isTouch then
		isToggled = false
		refresh()
	end
end)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
