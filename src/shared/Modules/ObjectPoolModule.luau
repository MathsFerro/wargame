--!strict
-- Reaproveita objetos criados e removidos com frequência. Regras em docs/architecture.md,
-- seção "Object Pool".

local DEFAULT_BATCH_SIZE = 25

export type PoolOptions<T> = {
	Create: () -> T,
	OnAcquire: (object: T) -> (),
	OnRelease: (object: T) -> (),
	InitialSize: number?,
	BatchSize: number?,
}

export type ObjectPool<T> = {
	Acquire: (self: ObjectPool<T>) -> T,
	Release: (self: ObjectPool<T>, object: T) -> (),
}

type PoolState = {
	_options: PoolOptions<any>,
	_available: { any },
}

local ObjectPool = {}
ObjectPool.__index = ObjectPool

local function createReleased(self: PoolState): any
	local object = self._options.Create()
	self._options.OnRelease(object)

	return object
end

-- Um lote por frame, para o aquecimento não travar o jogo
local function warmUp(self: PoolState, size: number, batchSize: number)
	local remaining = size

	while remaining > 0 do
		for _ = 1, math.min(batchSize, remaining) do
			table.insert(self._available, createReleased(self))
		end

		remaining -= batchSize
		task.wait()
	end
end

-- Antes do fim do aquecimento, ou com o pool vazio, cria sob demanda
function ObjectPool.Acquire(self: PoolState): any
	local object = table.remove(self._available) or createReleased(self)
	self._options.OnAcquire(object)

	return object
end

function ObjectPool.Release(self: PoolState, object: any)
	self._options.OnRelease(object)
	table.insert(self._available, object)
end

local ObjectPoolModule = {}

function ObjectPoolModule.new<T>(options: PoolOptions<T>): ObjectPool<T>
	local self = setmetatable({
		_options = options,
		_available = {},
	}, ObjectPool)

	task.spawn(warmUp, self, options.InitialSize or 0, options.BatchSize or DEFAULT_BATCH_SIZE)

	return (self :: any) :: ObjectPool<T>
end

return table.freeze(ObjectPoolModule)
