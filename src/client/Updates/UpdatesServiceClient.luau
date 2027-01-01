--!strict
-- Lê do server se há uma versão não vista e avisa que o jogador abriu a aba de novidades.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)

local player = Players.LocalPlayer
local events = ReplicatedStorage:WaitForChild("Events")
local updatesSeen = events:WaitForChild("UpdatesSeen") :: RemoteEvent

local UpdatesServiceClient = {}

-- false também enquanto os dados não carregam
function UpdatesServiceClient.hasUnseen(): boolean
	return player:GetAttribute(UpdatesConfig.UnseenAttribute) == true
end

function UpdatesServiceClient.onUnseenChanged(callback: () -> ()): RBXScriptConnection
	return player:GetAttributeChangedSignal(UpdatesConfig.UnseenAttribute):Connect(callback)
end

-- Só a intenção: quem decide a versão gravada é o server
function UpdatesServiceClient.markSeen()
	updatesSeen:FireServer()
end

return table.freeze(UpdatesServiceClient)
