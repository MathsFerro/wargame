--!strict
-- Botões do item visto no menu do "CHANGE": "EQUIP", que pulsa quando disponível, "EQUIPPED" e, no
-- item bloqueado, o botão inativo do que o libera, com o de compra ao lado quando há preço.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local screenConfig = LoadoutConfig.Screen
local config = screenConfig.Detail

-- Fração da linha de cada botão quando a compra divide a linha com o bloqueio
local SHARED_SCALE = 0.5

-- O que decide os botões
export type View = {
	isEquipped: boolean,
	isLocked: boolean,
	requiredLevel: number,
	packName: string?, -- com ele, o item bloqueado não depende do nível
	price: number?, -- com ele, o item bloqueado pode ser comprado
}

type State = {
	_width: number, -- medida de desenho da linha dos botões
	_equipButton: TextButton,
	_equipStroke: UIStroke,
	_equipScale: UIScale,
	_equipPulse: Tween,
	_buyButton: TextButton,
	_view: View,
	_isDeploying: boolean,
	_isShown: boolean, -- com o menu aberto
	_connections: { RBXScriptConnection },
}

local LoadoutItemActions = {}
LoadoutItemActions.__index = LoadoutItemActions

export type LoadoutItemActions = typeof(setmetatable({} :: State, LoadoutItemActions))

-- Ancorado no meio, para pulsar sem sair do lugar
local function createEquipButton(parent: Instance): TextButton
	local button = LoadoutElements.createCardButton("Equip", parent)
	button.AnchorPoint = Vector2.one / 2
	button.FontFace = menu.TitleFont
	button.Selectable = false

	return button
end

local function createPulse(scale: UIScale): Tween
	local info = TweenInfo.new(
		screenConfig.EquipPulseDuration,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		-1,
		true
	)

	return TweenService:Create(scale, info, { Scale = screenConfig.EquipPulseScale })
end

-- À direita do botão de bloqueio, com a outra metade da linha
local function createBuyButton(parent: Instance): TextButton
	local button = TileElements.createPriceButton("", parent)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.fromScale(1, 0.5)
	button.Size = UDim2.new(SHARED_SCALE, -config.ActionGap / 2, 1, 0)
	button.Visible = false

	return button
end

-- width: medida de desenho da linha dos botões, que enche o pai
function LoadoutItemActions.new(width: number, parent: Instance): LoadoutItemActions
	local equipButton = createEquipButton(parent)
	local equipScale = Instance.new("UIScale")
	equipScale.Parent = equipButton

	return setmetatable({
		_width = width,
		_equipButton = equipButton,
		_equipStroke = SettingsElements.addBorder(ui.BorderColor, equipButton),
		_equipScale = equipScale,
		_equipPulse = createPulse(equipScale),
		_buyButton = createBuyButton(parent),
		_view = { isEquipped = false, isLocked = false, requiredLevel = 0 } :: View,
		_isDeploying = false,
		_isShown = false,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutItemActions)
end

local function getEquipText(view: View): string
	if view.isEquipped then
		return config.EquippedText
	end
	if view.isLocked and view.packName then
		return config.PackText
	end
	if view.isLocked then
		return (string.gsub(config.ReachText, "{level}", tostring(view.requiredLevel)))
	end

	return config.EquipText
end

-- Sozinho, o "Equip" ocupa a linha inteira; com a compra, os dois a dividem. Sem compra durante o
-- "Deploy", como o "Equip"
local function refreshLayout(self: LoadoutItemActions)
	local view = self._view
	local price = if view.isLocked then view.price else nil
	local isShared = price ~= nil
	local widthScale = if isShared then SHARED_SCALE else 1
	local widthOffset = if isShared then -config.ActionGap / 2 else 0
	local buttonWidth = self._width * widthScale + widthOffset
	local maxTextSize = if isShared then config.SharedActionTextSize else config.ActionTextSize
	local equipButton = self._equipButton
	local buyButton = self._buyButton

	equipButton.Position = UDim2.new(widthScale / 2, widthOffset / 2, 0.5, 0)
	equipButton.Size = UDim2.new(widthScale, widthOffset, 1, 0)
	equipButton.Text = getEquipText(view)
	equipButton.TextSize =
		SettingsElements.getFittingTextSize(equipButton.Text, maxTextSize, buttonWidth)

	buyButton.Visible = isShared
	buyButton.Active = not self._isDeploying
	buyButton.AutoButtonColor = not self._isDeploying
	if price then
		buyButton.Text = (string.gsub(config.BuyText, "{price}", tostring(price)))
		buyButton.TextSize =
			SettingsElements.getFittingTextSize(buyButton.Text, maxTextSize, buttonWidth)
	end
end

-- Disponível, o "Equip" ganha contorno claro e pulsa
local function setHighlighted(self: LoadoutItemActions, isHighlighted: boolean, borderColor: Color3)
	self._equipStroke.Color = borderColor
	self._equipStroke.Thickness = if isHighlighted
		then screenConfig.ViewedBorderThickness
		else menu.BorderThickness

	if isHighlighted and self._isShown then
		self._equipPulse:Play()
		return
	end

	self._equipPulse:Cancel()
	self._equipScale.Scale = 1
end

local function refresh(self: LoadoutItemActions)
	refreshLayout(self)

	local view = self._view
	local button = self._equipButton
	local isEnabled = not view.isEquipped and not view.isLocked and not self._isDeploying
	button.Active = isEnabled
	button.AutoButtonColor = isEnabled

	if view.isEquipped then
		button.BackgroundColor3 = ui.CardColor
		button.TextColor3 = menu.TextColor
		setHighlighted(self, false, screenConfig.EquippedMarkColor)
		return
	end

	if isEnabled then
		button.BackgroundColor3 = ui.HighlightButtonColor
		button.TextColor3 = ui.DarkTextColor
		setHighlighted(self, true, screenConfig.EquipBorderColor)
		return
	end

	button.BackgroundColor3 = ui.DisabledButtonColor
	button.TextColor3 = menu.TextColor
	setHighlighted(self, false, if view.isLocked then ui.LockedColor else ui.BorderColor)
end

function LoadoutItemActions.show(self: LoadoutItemActions, view: View)
	self._view = view
	self._isShown = true
	refresh(self)
end

-- Sem "Equip" nem compra durante o pedido de "Deploy"
function LoadoutItemActions.setDeploying(self: LoadoutItemActions, isDeploying: boolean)
	if self._isDeploying == isDeploying then
		return
	end

	self._isDeploying = isDeploying
	refresh(self)
end

-- Com o menu fechado nada fica pulsando; o próximo show retoma
function LoadoutItemActions.pause(self: LoadoutItemActions)
	self._isShown = false
	self._equipPulse:Cancel()
	self._equipScale.Scale = 1
end

function LoadoutItemActions.onEquipPressed(self: LoadoutItemActions, callback: () -> ())
	table.insert(
		self._connections,
		self._equipButton.Activated:Connect(function()
			if self._equipButton.Active then
				callback()
			end
		end)
	)
end

function LoadoutItemActions.onBuyPressed(self: LoadoutItemActions, callback: () -> ())
	table.insert(
		self._connections,
		self._buyButton.Activated:Connect(function()
			if self._buyButton.Active then
				callback()
			end
		end)
	)
end

function LoadoutItemActions.Destroy(self: LoadoutItemActions)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._equipPulse:Cancel()
end

return LoadoutItemActions
