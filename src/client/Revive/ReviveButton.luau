--!strict
-- Botão "Revive" da tela de morte, com a quantidade ou, sem nenhuma, o preço. Aparece só quando o
-- server diz que a morte atual aceita o revive e há o que usar ou comprar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Notification = require(script.Parent.Parent.Notification.Notification)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ReviveServiceClient = require(script.Parent.ReviveServiceClient)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = ReviveConfig.Button

local player = Players.LocalPlayer

local ReviveButton = {}

-- nil sem saldo e sem como comprar
local function findText(): string?
	local count = ProductServiceClient.getSelfRevives()
	if count and count > 0 then
		return (string.gsub(config.StockText, "{count}", tostring(count)))
	end

	local price = ProductServiceClient.getSalePrice(ReviveConfig.ProductKey)

	return if price then (string.gsub(config.PriceText, "{price}", tostring(price))) else nil
end

local function createButton(parent: Instance): TextButton
	local button = SettingsElements.createButton("", parent)
	button.Name = "Revive"
	button.Size = UDim2.fromOffset(config.Size.X, config.Size.Y)
	button.BackgroundColor3 = ui.DeployColor
	button.TextSize = config.TextSize
	button.LayoutOrder = 2 -- à direita do "Edit Loadout"
	button.Visible = false

	return button
end

-- row é a linha de botões da tela de morte, que já some fora dela. Fica durante a sessão inteira
function ReviveButton.mount(row: Instance)
	local button = createButton(row)
	local isRequesting = false

	local function refresh()
		local text = findText()
		local isAvailable = player:GetAttribute(ReviveConfig.AvailableAttribute) == true
		button.Visible = isAvailable and text ~= nil
		button.Text = if isRequesting then config.BusyText else text or ""
		button.Active = not isRequesting
		button.AutoButtonColor = not isRequesting
		button.BackgroundColor3 = if isRequesting then ui.DisabledButtonColor else ui.DeployColor
	end

	button.Activated:Connect(function()
		if isRequesting then
			return
		end

		isRequesting = true
		refresh()
		local response = ReviveServiceClient.request()
		isRequesting = false
		refresh()
		if not response.Success then
			Notification.getShared(player:WaitForChild("PlayerGui")):show(response.Message)
		end
	end)

	player:GetAttributeChangedSignal(ReviveConfig.AvailableAttribute):Connect(refresh)
	ProductServiceClient.onChanged(refresh)
	refresh()
end

return table.freeze(ReviveButton)
