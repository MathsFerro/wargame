--!strict
-- Se o jogador local está subindo uma escada, pelo atributo que o server publica no personagem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)

local player = Players.LocalPlayer
local changed = Instance.new("BindableEvent")

local LadderState = {}

function LadderState.isClimbing(): boolean
	local character = player.Character

	return character ~= nil and character:GetAttribute(LadderConfig.CharacterAttribute) == true
end

function LadderState.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

local function watchCharacter(character: Model)
	-- A conexão acaba junto com o personagem
	character:GetAttributeChangedSignal(LadderConfig.CharacterAttribute):Connect(function()
		changed:Fire()
	end)
end

player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	watchCharacter(player.Character)
end

return table.freeze(LadderState)
