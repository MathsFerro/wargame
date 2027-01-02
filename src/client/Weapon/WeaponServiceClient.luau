--!strict
-- Comunicação da arma com o server. Só envia a intenção; o resultado vem dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local fireWeapon = events:WaitForChild("FireWeapon") :: RemoteEvent
local reloadWeapon = events:WaitForChild("ReloadWeapon") :: RemoteEvent
local cancelReload = events:WaitForChild("CancelReload") :: RemoteEvent
local setSpinning = events:WaitForChild("SetSpinning") :: RemoteEvent
local ammoChanged = events:WaitForChild("AmmoChanged") :: RemoteEvent
local hitConfirmed = events:WaitForChild("HitConfirmed") :: RemoteEvent
local eliminationConfirmed = events:WaitForChild("EliminationConfirmed") :: RemoteEvent
local assistConfirmed = events:WaitForChild("AssistConfirmed") :: RemoteEvent
local supportXpGained = events:WaitForChild("SupportXpGained") :: RemoteEvent

type AmmoCallback = (weaponId: string, ammo: number, isReloading: boolean) -> ()

-- Uma só conexão, que guarda o último estado: o server manda o pente no nascimento, e quem se
-- conecta depois não receberia esse primeiro envio
local ammoStates: { [string]: { ammo: number, isReloading: boolean } } = {}
local ammoCallbacks: { AmmoCallback } = {}

ammoChanged.OnClientEvent:Connect(function(weaponId: string, ammo: number, isReloading: boolean)
	ammoStates[weaponId] = { ammo = ammo, isReloading = isReloading }
	for _, callback in ammoCallbacks do
		task.spawn(callback, weaponId, ammo, isReloading)
	end
end)

-- O que o server confirma de cada acerto
export type Hit = {
	Target: Model?, -- nil se o alvo ainda não chegou a este client
	Position: Vector3,
	Damage: number,
	IsHeadshot: boolean,
	IsElimination: boolean,
	IsShielded: boolean, -- o alvo ainda tem escudo depois do golpe
	HasBrokenShield: boolean,
	IsSilent: boolean?, -- sem marcador nem som: outro acerto do mesmo golpe já os dá
}

local WeaponServiceClient = {}

function WeaponServiceClient.fire(origin: Vector3, direction: Vector3)
	fireWeapon:FireServer(origin, direction)
end

function WeaponServiceClient.reload()
	reloadWeapon:FireServer()
end

function WeaponServiceClient.cancelReload()
	cancelReload:FireServer()
end

function WeaponServiceClient.setSpinning(isSpinning: boolean)
	setSpinning:FireServer(isSpinning)
end

function WeaponServiceClient.onAmmoChanged(callback: AmmoCallback)
	table.insert(ammoCallbacks, callback)
	for weaponId, state in ammoStates do
		task.spawn(callback, weaponId, state.ammo, state.isReloading)
	end
end

function WeaponServiceClient.onHitConfirmed(callback: (hit: Hit) -> ())
	hitConfirmed.OnClientEvent:Connect(callback)
end

function WeaponServiceClient.onEliminationConfirmed(callback: (
	victimName: string,
	isHeadshot: boolean,
	isBot: boolean
) -> ())
	eliminationConfirmed.OnClientEvent:Connect(callback)
end

function WeaponServiceClient.onAssistConfirmed(callback: (
	victimName: string,
	isBot: boolean,
	points: number
) -> ())
	assistConfirmed.OnClientEvent:Connect(callback)
end

function WeaponServiceClient.onSupportXpGained(callback: (source: string, xp: number) -> ())
	supportXpGained.OnClientEvent:Connect(callback)
end

return table.freeze(WeaponServiceClient)
