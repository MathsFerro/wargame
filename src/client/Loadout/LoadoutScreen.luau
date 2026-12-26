--!strict
-- Tela de loadout: guarda as armas equipadas e a que está sendo vista, e monta as partes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutDeployButton = require(script.Parent.LoadoutDeployButton)
local LoadoutDetails = require(script.Parent.LoadoutDetails)
local LoadoutLayout = require(script.Parent.LoadoutLayout)
local LoadoutSlots = require(script.Parent.LoadoutSlots)
local LoadoutWeaponList = require(script.Parent.LoadoutWeaponList)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local config = LoadoutConfig.Screen

type State = {
	_layout: LoadoutLayout.Layout,
	_slots: LoadoutSlots.LoadoutSlots,
	_weapons: LoadoutWeaponList.LoadoutWeaponList,
	_details: LoadoutDetails.LoadoutDetails,
	_deployButton: LoadoutDeployButton.LoadoutDeployButton,
	_equipped: WeaponConfig.Loadout,
	_slot: WeaponConfig.Slot,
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
	self._weapons:show(self._slot, self._viewedId, equippedId)
	self._details:show(WeaponConfig.Weapons[self._viewedId], self._viewedId == equippedId)
end

-- Um slot sempre abre mostrando a arma equipada nele
local function selectSlot(self: LoadoutScreen, slot: WeaponConfig.Slot)
	self._slot = slot
	self._viewedId = self._equipped[slot]
	render(self)
end

local function view(self: LoadoutScreen, weaponId: string)
	self._viewedId = weaponId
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
		_weapons = LoadoutWeaponList.new(layout.cardColumn, function(weaponId)
			view(self, weaponId)
		end),
		_details = LoadoutDetails.new(layout.detailColumn),
		_deployButton = LoadoutDeployButton.new(layout.footer),
		_equipped = table.clone(WeaponConfig.DefaultLoadout),
		_slot = "Primary" :: WeaponConfig.Slot,
		_viewedId = WeaponConfig.DefaultLoadout.Primary,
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

function LoadoutScreen.open(self: LoadoutScreen, selection: WeaponConfig.Loadout)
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

-- As armas equipadas, não a que está só sendo vista
function LoadoutScreen.getSelection(self: LoadoutScreen): WeaponConfig.Loadout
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

-- Sem "Equip" durante o pedido: o personagem nasce com as armas já enviadas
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
	self._weapons:Destroy()
	self._details:Destroy()
	self._deployButton:Destroy()
	self._layout.screen:Destroy()
end

return LoadoutScreen
