--!strict
-- Pente de uma arma: gasto, recarga e cancelamento. A reserva não tem limite.
-- Na recarga por bala, cada uma entra depois de reloadDuration, e as já inseridas podem ser
-- disparadas, o que interrompe a recarga.

export type ChangeListener = (ammo: number, isReloading: boolean) -> ()

type State = {
	_size: number,
	_reloadDuration: number,
	_isPerShell: boolean,
	_ammo: number,
	_reloadThread: thread?,
	_onChanged: ChangeListener,
}

local Magazine = {}
Magazine.__index = Magazine

export type Magazine = typeof(setmetatable({} :: State, Magazine))

function Magazine.new(
	size: number,
	reloadDuration: number,
	isPerShell: boolean,
	onChanged: ChangeListener
): Magazine
	return setmetatable({
		_size = size,
		_reloadDuration = reloadDuration,
		_isPerShell = isPerShell,
		_ammo = size,
		_reloadThread = nil :: thread?,
		_onChanged = onChanged,
	}, Magazine)
end

function Magazine.getState(self: Magazine): (number, boolean)
	return self._ammo, self._reloadThread ~= nil
end

function Magazine.canFire(self: Magazine): boolean
	return self._ammo > 0 and (self._reloadThread == nil or self._isPerShell)
end

local function notify(self: Magazine)
	self._onChanged(self:getState())
end

local function scheduleInsert(self: Magazine)
	self._reloadThread = task.delay(self._reloadDuration, function()
		self._reloadThread = nil
		self._ammo = if self._isPerShell then self._ammo + 1 else self._size
		if self._ammo < self._size then
			scheduleInsert(self)
		end
		notify(self)
	end)
end

function Magazine.reload(self: Magazine): boolean
	if self._reloadThread or self._ammo == self._size then
		return false
	end

	scheduleInsert(self)
	notify(self)

	return true
end

function Magazine.cancelReload(self: Magazine)
	local reloadThread = self._reloadThread
	if not reloadThread then
		return
	end

	task.cancel(reloadThread)
	self._reloadThread = nil
	notify(self)
end

-- Gasta uma bala e recarrega sozinho quando o pente esvazia
function Magazine.consume(self: Magazine)
	if not self:canFire() then
		return
	end

	self:cancelReload()
	self._ammo -= 1

	if self._ammo == 0 then
		self:reload()
		return
	end

	notify(self)
end

function Magazine.refill(self: Magazine)
	self:cancelReload()
	self._ammo = self._size
	notify(self)
end

-- Fica com as balas de uma arma pega do chão
function Magazine.setAmmo(self: Magazine, ammo: number)
	self:cancelReload()
	self._ammo = math.clamp(math.floor(ammo), 0, self._size)
	notify(self)
end

function Magazine.Destroy(self: Magazine)
	if self._reloadThread then
		task.cancel(self._reloadThread)
		self._reloadThread = nil
	end
end

return Magazine
