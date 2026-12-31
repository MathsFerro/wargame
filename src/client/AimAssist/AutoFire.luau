--!strict
-- Tiro automático: diz se a arma pode atirar sozinha agora, com um inimigo no centro da mira há
-- tempo bastante. Quem atira é o controlador da arma, pelo caminho do tiro manual.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local AimAssistAccess = require(script.Parent.AimAssistAccess)
local AimAssistConfig = require(ReplicatedStorage.Shared.AimAssistConfig)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local AimTargets = require(script.Parent.AimTargets)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Shot = {
	character: Model, -- de quem atira
	weapon: WeaponConfig.Weapon,
	-- Os mesmos do tiro que sairia agora
	origin: Vector3,
	direction: Vector3,
}

local SETTING_NAME = "AutoFire"

local config = AimAssistConfig.AutoFire
local player = Players.LocalPlayer

-- Só existe com um inimigo na mira
local target: Model? = nil
local targetSince = 0

local AutoFire = {}

-- Arma com luneta só atira sozinha com ela toda aberta
local function isScopeReady(weapon: WeaponConfig.Weapon): boolean
	local item = ViewModelConfig.Items[weapon.Id]
	local aim = if item then item.Aim else nil
	if not aim or not aim.HasScope then
		return true
	end

	return AimDownSightsState.isAiming() and ViewModelHands.getScopeOpacity() >= 1
end

local function getMaxDistance(weapon: WeaponConfig.Weapon): number
	local distance = math.min(config.MaxDistance, weapon.Range)
	local falloff = weapon.DamageFalloff

	return if falloff then math.min(distance, falloff.EndDistance) else distance
end

local function isTypingInChat(): boolean
	local inputBar = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")

	return inputBar ~= nil and inputBar.IsFocused
end

-- Vale antes de procurar alvo. A própria proteção ao nascer não é gasta por um tiro automático
function AutoFire.canUse(character: Model, weapon: WeaponConfig.Weapon): boolean
	return config.IsEnabled
		and AimAssistAccess.canUse(SETTING_NAME)
		and not isTypingInChat()
		and isScopeReady(weapon)
		and not character:FindFirstChildOfClass("ForceField")
end

-- Chamar a cada frame em que o tiro automático pode agir. true com o alvo na mira há tempo bastante
function AutoFire.update(shot: Shot): boolean
	local team = player.Team
	local found = if team
		then AimTargets.findCentered({
			character = shot.character,
			teamName = team.Name,
			origin = shot.origin,
			direction = shot.direction,
			maxDistance = getMaxDistance(shot.weapon),
		})
		else nil

	-- Trocar de alvo recomeça a espera
	if found ~= target then
		target = found
		targetSince = os.clock()
	end

	return found ~= nil and os.clock() - targetSince >= config.ReactionTime
end

-- O próximo alvo espera de novo, mesmo sendo o mesmo de antes
function AutoFire.reset()
	target = nil
end

return table.freeze(AutoFire)
