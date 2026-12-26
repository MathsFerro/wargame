--!strict
-- Os números de dano na tela: um por alvo, reaproveitados e com teto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local DamageNumber = require(script.Parent.DamageNumber)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local WeaponServiceClient = require(script.Parent.Parent.Weapon.WeaponServiceClient)

local MAX_ACTIVE = CombatFeedbackConfig.DamageNumber.MaxActive

type Active = { number: DamageNumber.DamageNumber, target: Model? }

type State = {
	_pool: ObjectPoolModule.ObjectPool<DamageNumber.DamageNumber>,
	_created: { DamageNumber.DamageNumber }, -- todos os do pool, para o Destroy
	_active: { Active }, -- do mais antigo para o mais novo
	_connection: RBXScriptConnection?,
}

local DamageNumbers = {}
DamageNumbers.__index = DamageNumbers

export type DamageNumbers = typeof(setmetatable({} :: State, DamageNumbers))

-- parent precisa estar no PlayerGui
function DamageNumbers.new(parent: Instance): DamageNumbers
	local created: { DamageNumber.DamageNumber } = {}
	local pool = ObjectPoolModule.new({
		Create = function()
			local number = DamageNumber.new(parent)
			table.insert(created, number)
			return number
		end,
		-- Quem tira do pool o prepara com start
		OnAcquire = function(_: DamageNumber.DamageNumber) end,
		OnRelease = function(number: DamageNumber.DamageNumber)
			number:hide()
		end,
		InitialSize = MAX_ACTIVE,
	})

	return setmetatable(
		{ _pool = pool, _created = created, _active = {} :: { Active } },
		DamageNumbers
	)
end

local function release(self: DamageNumbers, index: number)
	local active = table.remove(self._active, index) :: Active
	self._pool:Release(active.number)
end

local function stopUpdating(self: DamageNumbers)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

local function update(self: DamageNumbers)
	local now = os.clock()
	for index = #self._active, 1, -1 do
		if self._active[index].number:update(now) then
			release(self, index)
		end
	end

	if #self._active == 0 then
		stopUpdating(self)
	end
end

-- O número do alvo que ainda não começou a cair
local function findNumber(self: DamageNumbers, target: Model?): DamageNumber.DamageNumber?
	if not target then
		return nil
	end

	local now = os.clock()
	for _, active in self._active do
		if active.target == target and not active.number:isFalling(now) then
			return active.number
		end
	end

	return nil
end

local function createNumber(
	self: DamageNumbers,
	hit: WeaponServiceClient.Hit
): DamageNumber.DamageNumber
	if #self._active >= MAX_ACTIVE then
		release(self, 1)
	end

	local number = self._pool:Acquire()
	number:start(hit.Target, hit.Position)
	table.insert(self._active, { number = number, target = hit.Target })

	return number
end

function DamageNumbers.add(self: DamageNumbers, hit: WeaponServiceClient.Hit)
	local number = findNumber(self, hit.Target) or createNumber(self, hit)
	number:add(hit)

	if not self._connection then
		self._connection = RunService.RenderStepped:Connect(function()
			update(self)
		end)
	end
end

function DamageNumbers.clear(self: DamageNumbers)
	for index = #self._active, 1, -1 do
		release(self, index)
	end
	stopUpdating(self)
end

function DamageNumbers.Destroy(self: DamageNumbers)
	self:clear()
	for _, number in self._created do
		number:Destroy()
	end
	table.clear(self._created)
end

return DamageNumbers
