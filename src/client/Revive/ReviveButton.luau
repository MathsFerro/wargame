--!strict
-- Botão "Revive" da tela de morte, com a quantidade ou, sem nenhuma, o preço. Aparece só quando o
-- server diz que a morte atual aceita o revive e há o que usar ou comprar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutEditButton = require(script.Parent.Parent.Loadout.LoadoutEditButton)
local Notification = require(script.Parent.Parent.Notification.Notification)
local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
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
	button.Size = LoadoutEditButton.SLOT_SIZE
	button.BackgroundColor3 = ui.DeployColor
	LoadoutEditButton.fitText(button, config.MaxTextSize, config.TextPadding)
	button.Visible = false

	return button
end

-- row é a linha de botões da tela de morte, e screen, a tela dela, que já some fora da morte. Fica
-- durante a sessão inteira
function ReviveButton.mount(row: Instance, screen: ScreenGui)
	local button = createButton(row)
	local notification =
		Notification.new(player:WaitForChild("PlayerGui"), NotificationConfig.DeathError)
	local isRequesting = false
	-- Desde quando o jogador o vê. nil escondido
	local shownAt: number? = nil

	local function refresh()
		local text = findText()
		local isAvailable = player:GetAttribute(ReviveConfig.AvailableAttribute) == true
		button.Visible = isAvailable and text ~= nil
		button.Text = if isRequesting then config.BusyText else text or ""
		button.Active = not isRequesting
		button.AutoButtonColor = not isRequesting
		button.BackgroundColor3 = if isRequesting then ui.DisabledButtonColor else ui.DeployColor

		local isShown = button.Visible and screen.Enabled
		shownAt = if isShown then shownAt or os.clock() else nil
	end

	button.Activated:Connect(function()
		if isRequesting or not shownAt or os.clock() - shownAt < config.TapDelay then
			return
		end

		isRequesting = true
		refresh()
		local response = ReviveServiceClient.request()
		isRequesting = false
		refresh()
		if not response.Success then
			notification:show(response.Message)
		end
	end)

	player:GetAttributeChangedSignal(ReviveConfig.AvailableAttribute):Connect(refresh)
	screen:GetPropertyChangedSignal("Enabled"):Connect(refresh)
	ProductServiceClient.onChanged(refresh)
	refresh()
end

return table.freeze(ReviveButton)
