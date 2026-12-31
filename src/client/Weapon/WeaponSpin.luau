--!strict
-- Giro dos canos da arma do jogador local: pede ao server só quando muda e calcula aqui o mesmo
-- progresso que ele, para o primeiro tiro sair quando ele já o aceita.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpinModule = require(ReplicatedStorage.Shared.Modules.SpinModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponServiceClient = require(script.Parent.WeaponServiceClient)

-- O último pedido enviado. O server o guarda na troca de item, e por isso ele não zera com ela
local isRequested = false
local spin: WeaponConfig.Spin? = nil -- o da arma na mão; nil se ela não gira
local state: SpinModule.State = SpinModule.STOPPED
local changed = Instance.new("BindableEvent")

local WeaponSpin = {}

-- Toda troca de item, inclusive por outra arma igual, recomeça com os canos parados
function WeaponSpin.setWeapon(weapon: WeaponConfig.Weapon?)
	spin = if weapon then weapon.Spin else nil
	state = SpinModule.STOPPED
end

function WeaponSpin.setOn(isOn: boolean)
	if spin and state.isOn ~= isOn then
		state = SpinModule.setOn(spin, state, isOn, os.clock())
	end
	if isRequested == isOn then
		return
	end

	isRequested = isOn
	WeaponServiceClient.setSpinning(isOn)
	changed:Fire()
end

function WeaponSpin.isOn(): boolean
	return isRequested
end

-- De 0 (parado) a 1 (completo)
function WeaponSpin.getProgress(): number
	return if spin then SpinModule.getProgress(spin, state, os.clock()) else 0
end

-- true também para a arma que não gira
function WeaponSpin.isReady(): boolean
	return spin == nil or WeaponSpin.getProgress() >= 1
end

function WeaponSpin.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(WeaponSpin)
