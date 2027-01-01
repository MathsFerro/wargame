--!strict
-- A arma de um bot durante uma vida: saque, cadência, pente e recarga, com os valores do catálogo. Quem
-- a cria chama Destroy no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local Magazine = require(script.Parent.Parent.Weapon.Magazine)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ShotBroadcast = require(script.Parent.Parent.Weapon.ShotBroadcast)
local ShotService = require(script.Parent.Parent.Weapon.ShotService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Options = {
	identity: ParticipantModule.Participant,
	character: Model,
	head: BasePart,
	weaponId: string,
}

type State = {
	_options: Options,
	_weapon: WeaponConfig.Weapon,
	_magazine: Magazine.Magazine,
	_nextShotTime: number,
}

local BotWeapon = {}
BotWeapon.__index = BotWeapon

export type BotWeapon = typeof(setmetatable({} :: State, BotWeapon))

local function createMagazine(options: Options, weapon: WeaponConfig.Weapon): Magazine.Magazine
	local wasReloading = false

	return Magazine.new(
		weapon.MagazineSize,
		weapon.ReloadDuration,
		weapon.ReloadsPerShell == true,
		function(_, isReloading)
			if isReloading and not wasReloading then
				ShotBroadcast.sendBotReload(options.identity, weapon.Id)
			end
			wasReloading = isReloading
		end
	)
end

-- Com a arma já na mão: o saque conta a partir daqui
function BotWeapon.new(options: Options): BotWeapon
	local weapon = WeaponConfig.Weapons[options.weaponId]

	return setmetatable({
		_options = options,
		_weapon = weapon,
		_magazine = createMagazine(options, weapon),
		_nextShotTime = os.clock() + weapon.DrawDuration,
	}, BotWeapon)
end

function BotWeapon.canFire(self: BotWeapon, now: number): boolean
	return now >= self._nextShotTime and self._magazine:canFire()
end

-- Só com canFire. A última bala começa a recarga sozinha. Retorna se feriu alguém
function BotWeapon.fire(self: BotWeapon, direction: Vector3): boolean
	local options, weapon = self._options, self._weapon
	self._nextShotTime = os.clock() + 1 / weapon.FireRate
	self._magazine:consume()

	local origin = options.head.Position
	local result = ShotService.shoot({
		shooter = options.identity,
		shooterCharacter = options.character,
		weapon = weapon,
		origin = origin,
		direction = direction,
	})
	ShotBroadcast.sendShot(
		options.identity,
		origin,
		{ WeaponId = weapon.Id, Impacts = result.Impacts }
	)
	CombatFeedbackService.reportHits(options.identity, result.Hits)

	return #result.Hits > 0
end

-- A arma voltou à mão: o saque conta de novo
function BotWeapon.draw(self: BotWeapon)
	self._nextShotTime = math.max(self._nextShotTime, os.clock() + self._weapon.DrawDuration)
end

function BotWeapon.getState(self: BotWeapon): (number, boolean)
	return self._magazine:getState()
end

-- Aproveita uma folga para encher o pente, se ele tem esta fração ou menos
function BotWeapon.reloadIfLow(self: BotWeapon, ratio: number)
	local ammo, isReloading = self._magazine:getState()
	if not isReloading and ammo <= self._weapon.MagazineSize * ratio then
		self._magazine:reload()
	end
end

function BotWeapon.Destroy(self: BotWeapon)
	self._magazine:Destroy()
end

return BotWeapon
