--!strict
-- Um tipo de efeito curto: pool com teto e animação. Uma única conexão anima todos os tipos,
-- e só existe enquanto houver efeito ativo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local RENDER_STEP_NAME = "ShotEffects"
-- Depois do ViewModel, para o clarão usar a posição da arma no frame atual
local RENDER_PRIORITY = Enum.RenderPriority.Camera.Value + 3

export type Options<T> = {
	Create: () -> T,
	Show: (object: T) -> (),
	Hide: (object: T) -> (),
	MaxActive: number,
}

type Active = {
	object: any,
	duration: number,
	elapsed: number,
	animate: (object: any, progress: number) -> (), -- progress vai de 0 a 1
}

type State = {
	_pool: ObjectPoolModule.ObjectPool<any>,
	_maxActive: number,
	_active: { Active }, -- do mais antigo para o mais novo
}

local EffectGroup = {}
EffectGroup.__index = EffectGroup

export type EffectGroup = typeof(setmetatable({} :: State, EffectGroup))

local runningGroups: { [EffectGroup]: boolean } = {}
local isBound = false

local function release(group: EffectGroup, index: number)
	local active = table.remove(group._active, index) :: Active
	group._pool:Release(active.object)
end

-- Anima antes de avançar o tempo, para todo efeito aparecer em pelo menos um frame
local function updateGroup(group: EffectGroup, deltaTime: number)
	for index = #group._active, 1, -1 do
		local active = group._active[index]
		if active.elapsed >= active.duration then
			release(group, index)
			continue
		end

		active.animate(active.object, active.elapsed / active.duration)
		active.elapsed += deltaTime
	end

	if #group._active == 0 then
		runningGroups[group] = nil
	end
end

local function update(deltaTime: number)
	for group in runningGroups do
		updateGroup(group, deltaTime)
	end

	if next(runningGroups) == nil then
		RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
		isBound = false
	end
end

function EffectGroup.new<T>(options: Options<T>): EffectGroup
	local pool = ObjectPoolModule.new({
		Create = options.Create,
		OnAcquire = options.Show,
		OnRelease = options.Hide,
		InitialSize = options.MaxActive,
	})

	return setmetatable({
		_pool = (pool :: any) :: ObjectPoolModule.ObjectPool<any>,
		_maxActive = options.MaxActive,
		_active = {},
	}, EffectGroup)
end

function EffectGroup.play(
	self: EffectGroup,
	duration: number,
	animate: (object: any, progress: number) -> ()
): any
	if #self._active >= self._maxActive then
		release(self, 1)
	end

	local object = self._pool:Acquire()
	animate(object, 0)
	table.insert(self._active, {
		object = object,
		duration = duration,
		elapsed = 0,
		animate = animate,
	})
	runningGroups[self] = true

	if not isBound then
		isBound = true
		RunService:BindToRenderStep(RENDER_STEP_NAME, RENDER_PRIORITY, update)
	end

	-- Para quem chama definir o que não muda durante o efeito
	return object
end

return EffectGroup
