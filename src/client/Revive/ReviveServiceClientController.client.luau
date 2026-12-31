--!strict
-- Aviso da compra da tela de morte que ficou no saldo. Tem a própria Notification: a compartilhada é
-- escondida por outras features, como ao nascer, e fica atrás da tela de loadout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Notification = require(script.Parent.Parent.Notification.Notification)
local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ReviveServiceClient = require(script.Parent.ReviveServiceClient)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local notification = Notification.new(playerGui, NotificationConfig.Info)

ReviveServiceClient.onPurchaseSaved(function()
	notification:show(ReviveConfig.SavedMessage)
end)
