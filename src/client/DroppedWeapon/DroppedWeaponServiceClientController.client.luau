--!strict
-- Entrada das armas no chão no client: desenha cada uma e liga o prompt de quem pode pegar.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local DroppedWeaponServiceClient = require(script.Parent.DroppedWeaponServiceClient)
local DroppedWeaponView = require(script.Parent.DroppedWeaponView)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)

type Entry = { view: DroppedWeaponView.DroppedWeaponView, connection: RBXScriptConnection }

local player = Players.LocalPlayer
local entries: { [Instance]: Entry } = {}
local diedConnection: RBXScriptConnection? = nil

local function canPickUp(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil
		and humanoid.Health > 0
		and not ActionLock.isLocked()
		and not LadderState.isClimbing()
end

local function refreshAll()
	local isUsable = canPickUp()
	for _, entry in entries do
		entry.view:setUsable(isUsable)
	end
end

local function removeDrop(part: Instance)
	local entry = entries[part]
	if entry then
		entries[part] = nil
		entry.connection:Disconnect()
		entry.view:Destroy()
	end
end

local function addDrop(part: Instance)
	local weaponId = part:GetAttribute(DroppedWeaponConfig.WeaponAttribute)
	if not part:IsA("BasePart") or type(weaponId) ~= "string" or entries[part] then
		return
	end
	-- Na recriação adiada, o objeto já pode ter saído do mapa
	if not part:IsDescendantOf(workspace) then
		return
	end

	local view = DroppedWeaponView.new(part, weaponId, DroppedWeaponServiceClient.pickUp)
	view:setUsable(canPickUp())
	entries[part] = {
		view = view,
		connection = part.AttributeChanged:Connect(function(attribute)
			-- O objeto foi reaproveitado para outra arma sem sair do mapa
			if attribute == DroppedWeaponConfig.SerialAttribute then
				removeDrop(part)
				-- Adiado, para os outros atributos da arma nova já terem chegado
				task.defer(addDrop, part)
			elseif attribute == DroppedWeaponConfig.PositionAttribute then
				view:place()
			end
		end),
	}
end

local function watchCharacter(character: Model)
	if diedConnection then
		diedConnection:Disconnect()
		diedConnection = nil
	end

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter renascido durante a espera
	if player.Character ~= character then
		return
	end

	diedConnection = humanoid.Died:Connect(refreshAll)
	refreshAll()
end

ActionLock.onChanged(refreshAll)
LadderState.onChanged(refreshAll)

CollectionService:GetInstanceAddedSignal(DroppedWeaponConfig.Tag):Connect(addDrop)
CollectionService:GetInstanceRemovedSignal(DroppedWeaponConfig.Tag):Connect(removeDrop)
for _, part in CollectionService:GetTagged(DroppedWeaponConfig.Tag) do
	addDrop(part)
end

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	for _, entry in entries do
		entry.view:blink(now)
	end
end)

player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	watchCharacter(player.Character)
end
