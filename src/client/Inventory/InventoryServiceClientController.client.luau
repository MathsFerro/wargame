--!strict
-- Entrada da barra de itens: toque, clique, teclas 1 a 5 e B, e scroll, no lugar da barra do Roblox.
-- Equipar é só trocar a Tool; o server acompanha a troca como antes.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local GadgetServiceClient = require(script.Parent.Parent.Gadget.GadgetServiceClient)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local InventoryHud = require(script.Parent.InventoryHud)
local Notification = require(script.Parent.Parent.Notification.Notification)
local ShieldBoxConfig = require(ReplicatedStorage.Shared.ShieldBoxConfig)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponServiceClient = require(script.Parent.Parent.Weapon.WeaponServiceClient)

-- O que só existe enquanto o personagem está vivo
type Life = {
	character: Model,
	humanoid: Humanoid,
	backpack: Instance?, -- a mochila desta vida
	connections: { RBXScriptConnection },
}

local PRIMARY_SLOT = 1

local player = Players.LocalPlayer
local currentLife: Life? = nil
-- A da vida anterior ainda pode existir no nascimento, com a arma do loadout antigo
local previousBackpack: Instance? = nil
-- Quando começou a recarga em andamento de cada arma, em os.clock()
local reloadStartTimes: { [string]: number } = {}
-- Balas no pente de cada arma. Não zera na morte: o envio do nascimento pode vir antes dele
local ammoCounts: { [string]: number } = {}
local hud: InventoryHud.InventoryHud
local notification = Notification.getShared(player:WaitForChild("PlayerGui"))

local function findTool(life: Life, toolNames: { string }): Tool?
	for _, container in { life.character :: Instance, life.backpack } do
		for _, child in container:GetChildren() do
			if child:IsA("Tool") and table.find(toolNames, child.Name) then
				return child
			end
		end
	end

	return nil
end

-- A recarga do gadget aparece também com ele guardado; a da arma, só na mão
local function findCooldown(toolName: string, equippedName: string?): (number?, number?)
	local cooldown = GadgetServiceClient.getCooldown(toolName)
	if cooldown then
		return cooldown.startedAt, cooldown.duration
	end

	local weapon = WeaponConfig.Weapons[toolName]
	if not weapon or toolName ~= equippedName then
		return nil, nil
	end

	return reloadStartTimes[toolName], weapon.ReloadDuration
end

local function refresh()
	local life = currentLife
	if not life then
		return
	end

	local equipped = life.character:FindFirstChildOfClass("Tool")
	local equippedName = if equipped then equipped.Name else nil
	for index, slot in InventoryConfig.Slots do
		local tool = if slot.ToolNames then findTool(life, slot.ToolNames) else nil
		-- Entre a mochila e a mão a Tool some por um instante; o ícone fica
		if tool then
			hud:setItem(index, tool.Name)
			local ammo = ammoCounts[tool.Name]
			if ammo then
				hud:setCount(index, ammo)
			end
			hud:setCooldown(index, findCooldown(tool.Name, equippedName))
		end
	end

	hud:setEquipped(equippedName)
end

-- Só gadgets têm recarga que impede o saque: a da arma acontece com ela na mão
local function isRecharging(toolName: string): boolean
	return GadgetServiceClient.getCooldown(toolName) ~= nil
end

local function warnRecharging(toolName: string)
	local cooldown = GadgetServiceClient.getCooldown(toolName)
	local gadget = GadgetConfig.Gadgets[toolName]
	if not cooldown or not gadget then
		return
	end

	local remaining = cooldown.startedAt + cooldown.duration - os.clock()
	local message = string.gsub(GadgetConfig.CooldownMessage, "{name}", gadget.DisplayName)
	local seconds = tostring(math.max(1, math.ceil(remaining)))
	notification:show((string.gsub(message, "{seconds}", seconds)))
end

-- Tocar no item que está na mão o guarda
local function selectSlot(index: number)
	local life = currentLife
	local toolNames = InventoryConfig.Slots[index].ToolNames
	if not life or not toolNames or life.humanoid.Health <= 0 then
		return
	end
	if ActionLock.isLocked() then
		return
	end

	local tool = findTool(life, toolNames)
	if not tool then
		return
	end

	if tool.Parent == life.character then
		life.humanoid:UnequipTools()
		return
	end

	if isRecharging(tool.Name) then
		warnRecharging(tool.Name)
		return
	end

	life.humanoid:EquipTool(tool)
end

-- Quem usa a caixa com o martelo na mão sai dela com a arma primária
local function onPromptTriggered(prompt: ProximityPrompt)
	local life = currentLife
	if not life or prompt.Name ~= ShieldBoxConfig.Prompt.Name then
		return
	end

	if life.character:FindFirstChild(BlockPlacementConfig.ToolName) then
		selectSlot(PRIMARY_SLOT)
	end
end

local function findSlotIndex(toolName: string): number?
	for index, slot in InventoryConfig.Slots do
		if slot.ToolNames and table.find(slot.ToolNames, toolName) then
			return index
		end
	end

	return nil
end

-- Vai ao próximo slot com item no sentido dado, dando a volta e pulando os reservados e o
-- gadget em recarga. De mãos vazias, começa pela ponta da barra
local function cycleSlot(step: number)
	local life = currentLife
	if not life then
		return
	end

	local slotCount = #InventoryConfig.Slots
	local equipped = life.character:FindFirstChildOfClass("Tool")
	local equippedIndex = if equipped then findSlotIndex(equipped.Name) else nil
	local startIndex = equippedIndex or (if step > 0 then 0 else slotCount + 1)

	for offset = 1, slotCount do
		local index = (startIndex - 1 + step * offset) % slotCount + 1
		-- Voltar ao item da mão o guardaria
		if index == equippedIndex then
			return
		end

		local toolNames = InventoryConfig.Slots[index].ToolNames
		local tool = if toolNames then findTool(life, toolNames) else nil
		if tool and not isRecharging(tool.Name) then
			selectSlot(index)
			return
		end
	end
end

local function watchContainer(container: Instance, connections: { RBXScriptConnection })
	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			refresh()
		end
	end

	table.insert(connections, container.ChildAdded:Connect(onChildChanged))
	table.insert(connections, container.ChildRemoved:Connect(onChildChanged))
end

local function endLife()
	hud:setVisible(false)
	for index in InventoryConfig.Slots do
		hud:setCooldown(index)
	end
	table.clear(reloadStartTimes)

	local life = currentLife
	if not life then
		return
	end

	currentLife = nil
	previousBackpack = life.backpack
	for _, connection in life.connections do
		connection:Disconnect()
	end
end

local function watchBackpack(life: Life, backpack: Instance)
	life.backpack = backpack
	watchContainer(backpack, life.connections)
end

-- As Tools são entregues pelo server depois do nascimento, e a mochila nova pode chegar depois
local function watchTools(life: Life)
	watchContainer(life.character, life.connections)

	for _, child in player:GetChildren() do
		if child:IsA("Backpack") and child ~= previousBackpack then
			watchBackpack(life, child)
		end
	end

	table.insert(
		life.connections,
		player.ChildAdded:Connect(function(child)
			if child:IsA("Backpack") then
				watchBackpack(life, child)
				refresh()
			end
		end)
	)
end

local function startLife(character: Model)
	-- Repetido para o mesmo personagem, descartaria a mochila atual como se fosse a anterior
	if currentLife and currentLife.character == character then
		return
	end
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	local life: Life = {
		character = character,
		humanoid = humanoid,
		connections = { humanoid.Died:Connect(endLife) },
	}
	currentLife = life

	watchTools(life)
	refresh()
	hud:setVisible(true)
end

local function onAmmoChanged(weaponId: string, ammo: number, isReloading: boolean)
	ammoCounts[weaponId] = ammo
	if not isReloading then
		reloadStartTimes[weaponId] = nil
	elseif not reloadStartTimes[weaponId] then
		reloadStartTimes[weaponId] = os.clock()
	end

	local life = currentLife
	if life then
		refresh()
	end
end

local function onInputBegan(input: InputObject, isGameProcessed: boolean)
	if isGameProcessed then
		return
	end

	for index, slot in InventoryConfig.Slots do
		if input.KeyCode == slot.Key then
			selectSlot(index)
			return
		end
	end
end

-- Rolar para baixo avança na barra
local function onInputChanged(input: InputObject, isGameProcessed: boolean)
	if isGameProcessed or input.UserInputType ~= Enum.UserInputType.MouseWheel then
		return
	end

	local scrolled = input.Position.Z
	if scrolled == 0 then
		return
	end

	cycleSlot(if scrolled < 0 then 1 else -1)
end

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
hud = InventoryHud.new(player:WaitForChild("PlayerGui"), selectSlot)
-- Os selos das teclas não fazem sentido no toque
TouchInput.observe(function(isTouch)
	hud:setBadgesVisible(not isTouch)
end)

WeaponServiceClient.onAmmoChanged(onAmmoChanged)
GadgetServiceClient.onCooldownChanged(refresh)
UserInputService.InputBegan:Connect(onInputBegan)
UserInputService.InputChanged:Connect(onInputChanged)
ProximityPromptService.PromptTriggered:Connect(onPromptTriggered)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
