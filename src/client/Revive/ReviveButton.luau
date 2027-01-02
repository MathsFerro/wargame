--!strict
-- Botão "Revive" da tela de morte, com a quantidade ou, sem nenhuma, o convite à compra. Aparece só
-- quando o server diz que a morte atual aceita o revive e há o que usar ou comprar. Sem saldo, o
-- toque abre o menu de compra, e o tempo do respawn fica parado enquanto ele está aberto e enquanto
-- uma compra creditada não revive.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutEditButton = require(script.Parent.Parent.Loadout.LoadoutEditButton)
local Notification = require(script.Parent.Parent.Notification.Notification)
local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
local ProductServiceClient = require(script.Parent.Parent.Product.ProductServiceClient)
local RespawnPauseState = require(script.Parent.RespawnPauseState)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ReviveOfferWindow = require(script.Parent.ReviveOfferWindow)
local ReviveServiceClient = require(script.Parent.ReviveServiceClient)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = ReviveConfig.Button

local player = Players.LocalPlayer

local ReviveButton = {}

local function hasStock(): boolean
	local count = ProductServiceClient.getSelfRevives()

	return count ~= nil and count > 0
end

-- Os pacotes que podem ser comprados agora, na ordem do menu
local function findOnSale(): { string }
	local productKeys: { string } = {}
	for _, productKey in ReviveConfig.ProductKeys do
		if ProductServiceClient.getSalePrice(productKey) then
			table.insert(productKeys, productKey)
		end
	end

	return productKeys
end

-- nil sem saldo e sem como comprar
local function findText(onSale: { string }): string?
	if hasStock() then
		local count = ProductServiceClient.getSelfRevives()
		return (string.gsub(config.StockText, "{count}", tostring(count)))
	end

	return if #onSale > 0 then config.BuyText else nil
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
	local playerGui = player:WaitForChild("PlayerGui")
	local button = createButton(row)
	local window = ReviveOfferWindow.mount(playerGui)
	local deathNotification = Notification.new(playerGui, NotificationConfig.DeathError)
	-- O aviso da tela de morte ficaria atrás do menu
	local menuNotification = Notification.new(playerGui, NotificationConfig.ReviveMenuError)
	local isRequesting = false
	-- Desde quando o jogador o vê. nil escondido
	local shownAt: number? = nil
	-- Fecha o menu quando o server deixa de segurar o tempo
	local timeoutThread: thread? = nil

	local function isRevivePending(): boolean
		return player:GetAttribute(ReviveConfig.PendingAttribute) == true
	end

	-- A mesma pausa do server
	local function refreshPause()
		RespawnPauseState.setPaused(window.isOpen() or (shownAt ~= nil and isRevivePending()))
	end

	local function stopTimeout()
		if timeoutThread then
			task.cancel(timeoutThread)
			timeoutThread = nil
		end
	end

	local function closeWindow()
		if not window.isOpen() then
			return
		end

		stopTimeout()
		window.hide()
		refreshPause()
		ReviveServiceClient.setMenuOpen(false)
	end

	-- Os mesmos prazos do server: o do menu e, com uma compra em andamento, o dela
	local function restartTimeout(duration: number)
		stopTimeout()
		timeoutThread = task.delay(duration, function()
			-- Solta antes, para o closeWindow não cancelar a própria thread
			timeoutThread = nil
			closeWindow()
		end)
	end

	local function openWindow()
		window.show()
		refreshPause()
		ReviveServiceClient.setMenuOpen(true)
		restartTimeout(ReviveConfig.MenuTimeout)
	end

	local function refresh()
		local text = findText(findOnSale())
		local isAvailable = player:GetAttribute(ReviveConfig.AvailableAttribute) == true
		local isBusy = isRequesting or isRevivePending()
		button.Visible = isAvailable and text ~= nil
		button.Text = if isBusy then config.BusyText else text or ""
		button.Active = not isBusy
		button.AutoButtonColor = not isBusy
		button.BackgroundColor3 = if isBusy then ui.DisabledButtonColor else ui.DeployColor

		local isShown = button.Visible and screen.Enabled
		shownAt = if isShown then shownAt or os.clock() else nil
		-- O menu só serve a quem vê o botão e continua sem saldo
		if not shownAt or hasStock() then
			closeWindow()
		end
		refreshPause()
	end

	-- productKey é o pacote a comprar, de quem não tem saldo
	local function request(productKey: string?)
		isRequesting = true
		refresh()
		local response = ReviveServiceClient.request(productKey)
		isRequesting = false
		refresh()
		if response.Success then
			-- Com o menu aberto, o pedido aceito abriu a compra
			if window.isOpen() then
				restartTimeout(ReviveConfig.PurchaseTimeout)
			end
			return
		end

		local notification = if window.isOpen() then menuNotification else deathNotification
		notification:show(response.Message)
	end

	button.Activated:Connect(function()
		if
			isRequesting
			or isRevivePending()
			or not shownAt
			or os.clock() - shownAt < config.TapDelay
		then
			return
		end

		if hasStock() then
			request(nil)
			return
		end

		local onSale = findOnSale()
		if #onSale > 1 then
			openWindow()
			return
		end

		-- Com um pacote só à venda, não há o que escolher
		request(onSale[1])
	end)

	-- O menu continua aberto: se a compra for cancelada, o jogador ainda pode escolher o outro pacote
	window.onChosen(function(productKey)
		if not isRequesting then
			request(productKey)
		end
	end)
	window.onClosePressed(closeWindow)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function()
		if window.isOpen() then
			restartTimeout(ReviveConfig.MenuTimeout)
		end
	end)

	player:GetAttributeChangedSignal(ReviveConfig.AvailableAttribute):Connect(refresh)
	player:GetAttributeChangedSignal(ReviveConfig.PendingAttribute):Connect(refresh)
	screen:GetPropertyChangedSignal("Enabled"):Connect(refresh)
	ProductServiceClient.onChanged(refresh)
	refresh()
end

return table.freeze(ReviveButton)
