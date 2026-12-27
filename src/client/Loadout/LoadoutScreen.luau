--!strict
-- Tela de loadout: guarda os itens equipados e o que está sendo visto, e monta as partes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutDeployButton = require(script.Parent.LoadoutDeployButton)
local LoadoutDetails = require(script.Parent.LoadoutDetails)
local LoadoutItemList = require(script.Parent.LoadoutItemList)
local LoadoutLayout = require(script.Parent.LoadoutLayout)
local LoadoutSlots = require(script.Parent.LoadoutSlots)

local config = LoadoutConfig.Screen

type State = {
	_layout: LoadoutLayout.Layout,
	_slots: LoadoutSlots.LoadoutSlots,
	_items: LoadoutItemList.LoadoutItemList,
	_details: LoadoutDetails.LoadoutDetails,
	_deployButton: LoadoutDeployButton.LoadoutDeployButton,
	_equipped: LoadoutConfig.Loadout,
	_slot: LoadoutConfig.Slot,
	_viewedId: string,
	_darkenTween: Tween,
}

local LoadoutScreen = {}
LoadoutScreen.__index = LoadoutScreen

export type LoadoutScreen = typeof(setmetatable({} :: State, LoadoutScreen))

local function render(self: LoadoutScreen)
	local equippedId = self._equipped[self._slot]

	self._slots:setEquipped(self._equipped)
	self._slots:setSelected(self._slot)
	self._items:show(self._slot, self._viewedId, equippedId)
	self._details:show(LoadoutCatalog.Items[self._viewedId], self._viewedId == equippedId)
end

-- Um slot sempre abre mostrando o item equipado nele
local function selectSlot(self: LoadoutScreen, slot: LoadoutConfig.Slot)
	self._slot = slot
	self._viewedId = self._equipped[slot]
	render(self)
end

local function view(self: LoadoutScreen, itemId: string)
	self._viewedId = itemId
	render(self)
end

local function equipViewed(self: LoadoutScreen)
	self._equipped[self._slot] = self._viewedId
	render(self)
end

function LoadoutScreen.new(playerGui: Instance): LoadoutScreen
	local layout = LoadoutLayout.create(playerGui)
	local self: LoadoutScreen

	self = setmetatable({
		_layout = layout,
		_slots = LoadoutSlots.new(layout.slotColumn, function(slot)
			selectSlot(self, slot)
		end),
		_items = LoadoutItemList.new(layout.cardColumn, function(itemId)
			view(self, itemId)
		end),
		_details = LoadoutDetails.new(layout.detailColumn),
		_deployButton = LoadoutDeployButton.new(layout.footer),
		_equipped = table.clone(LoadoutConfig.DefaultLoadout),
		_slot = "Primary" :: LoadoutConfig.Slot,
		_viewedId = LoadoutConfig.DefaultLoadout.Primary,
		_darkenTween = TweenService:Create(
			layout.backdrop,
			TweenInfo.new(config.DarkenDuration),
			{ BackgroundTransparency = config.DarkBackdropTransparency }
		),
	}, LoadoutScreen)

	self._details:onEquipPressed(function()
		equipViewed(self)
	end)
	self:setCountdown(0)

	return self
end

function LoadoutScreen.open(self: LoadoutScreen, selection: LoadoutConfig.Loadout)
	self._equipped = table.clone(selection)
	self._deployButton:setMessage("")
	selectSlot(self, "Primary")
	self._darkenTween:Cancel()
	self._layout.backdrop.BackgroundTransparency = config.BackdropTransparency
	self._layout.screen.Enabled = true
end

function LoadoutScreen.close(self: LoadoutScreen)
	self._layout.screen.Enabled = false
end

function LoadoutScreen.isOpen(self: LoadoutScreen): boolean
	return self._layout.screen.Enabled
end

-- Os itens equipados, não o que está só sendo visto
function LoadoutScreen.getSelection(self: LoadoutScreen): LoadoutConfig.Loadout
	return table.clone(self._equipped)
end

-- A volta da contagem encerra o pedido em andamento
function LoadoutScreen.setCountdown(self: LoadoutScreen, remainingSeconds: number)
	self._layout.warning.Visible = false
	self._deployButton:setCountdown(remainingSeconds)
	self._details:setDeploying(false)
end

-- Jogador vivo: confirma a troca para o próximo nascimento, com o aviso
function LoadoutScreen.setNextRespawn(self: LoadoutScreen)
	self._layout.warning.Visible = true
	self._deployButton:setNextRespawn()
	self._details:setDeploying(false)
end

-- Volta ao normal na próxima abertura
function LoadoutScreen.darken(self: LoadoutScreen)
	self._darkenTween:Play()
end

-- Sem "Equip" durante o pedido: o personagem nasce com os itens já enviados
function LoadoutScreen.setDeploying(self: LoadoutScreen)
	self._deployButton:setDeploying()
	self._details:setDeploying(true)
end

function LoadoutScreen.setMessage(self: LoadoutScreen, message: string)
	self._deployButton:setMessage(message)
end

function LoadoutScreen.onDeployPressed(self: LoadoutScreen, callback: () -> ())
	self._deployButton:onPressed(callback)
end

function LoadoutScreen.Destroy(self: LoadoutScreen)
	for _, connection in self._layout.connections do
		connection:Disconnect()
	end
	self._slots:Destroy()
	self._items:Destroy()
	self._details:Destroy()
	self._deployButton:Destroy()
	self._layout.screen:Destroy()
end

return LoadoutScreen
