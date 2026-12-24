--!strict
-- Mola genérica para animações visuais. Uso e exemplos em docs/architecture.md, seção "Spring".

local RunService = game:GetService("RunService")

local SpringConfig = require(script.Parent.Parent.SpringConfig)
local SpringSolverModule = require(script.Parent.SpringSolverModule)
local SpringValueModule = require(script.Parent.SpringValueModule)

export type SpringParameters = {
	Frequency: number?,
	DampingRatio: number?,
}

export type SpringOptions = {
	Frequency: number?,
	DampingRatio: number?,
	Manual: boolean?,
}

export type Spring<T> = {
	Bind: (self: Spring<T>, callback: (value: T) -> ()) -> (),
	SetTarget: (self: Spring<T>, target: T) -> (),
	Impulse: (self: Spring<T>, velocity: T) -> (),
	SetPosition: (self: Spring<T>, position: T) -> (),
	Configure: (self: Spring<T>, parameters: SpringParameters) -> (),
	GetPosition: (self: Spring<T>) -> T,
	IsAtRest: (self: Spring<T>) -> boolean,
	Step: (self: Spring<T>, deltaTime: number) -> (),
	Destroy: (self: Spring<T>) -> (),
}

type SpringState = {
	_kind: string,
	_position: { number },
	_velocity: { number },
	_target: { number },
	_frequency: number,
	_dampingRatio: number,
	_callback: ((value: any) -> ())?,
	_isManual: boolean,
	_isAtRest: boolean,
	_isDestroyed: boolean,
}

local Spring = {}
Spring.__index = Spring

-- Molas automáticas em movimento, todas atualizadas por uma única conexão
local activeSprings: { [SpringState]: true } = {}
local heartbeatConnection: RBXScriptConnection? = nil

local advance: (spring: SpringState, deltaTime: number) -> ()

local function stepActiveSprings(deltaTime: number)
	-- Cópia porque um callback pode acordar outra mola durante a iteração
	for spring in table.clone(activeSprings) do
		if activeSprings[spring] then
			advance(spring, deltaTime)
		end
	end
end

local function setActive(spring: SpringState, isActive: boolean)
	activeSprings[spring] = if isActive then true else nil

	if next(activeSprings) and not heartbeatConnection then
		heartbeatConnection = RunService.Heartbeat:Connect(stepActiveSprings)
	elseif not next(activeSprings) and heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

local function refreshRest(spring: SpringState)
	local isAtRest = true
	for index, target in spring._target do
		if spring._position[index] ~= target or spring._velocity[index] ~= 0 then
			isAtRest = false
			break
		end
	end

	spring._isAtRest = isAtRest

	if not spring._isManual then
		setActive(spring, not isAtRest)
	end
end

local function notify(spring: SpringState)
	if not spring._callback then
		return
	end

	-- Em outra thread, um erro do callback vai para o Output sem interromper as outras molas
	task.spawn(spring._callback, SpringValueModule.fromComponents(spring._kind, spring._position))
end

function advance(spring: SpringState, deltaTime: number)
	local a, b, c, d =
		SpringSolverModule.getCoefficients(deltaTime, spring._frequency, spring._dampingRatio)
	local isSettled = true

	for index, target in spring._target do
		local offset = spring._position[index] - target
		local velocity = spring._velocity[index]
		local newOffset = a * offset + b * velocity
		local newVelocity = c * offset + d * velocity

		spring._position[index] = target + newOffset
		spring._velocity[index] = newVelocity

		if
			math.abs(newOffset) >= SpringConfig.PositionRestLimit
			or math.abs(newVelocity) >= SpringConfig.VelocityRestLimit
		then
			isSettled = false
		end
	end

	if isSettled then
		spring._position = table.clone(spring._target)
		spring._velocity = table.create(#spring._target, 0)
		refreshRest(spring)
	end

	-- Por último: o callback pode chamar outros métodos desta mola
	notify(spring)
end

local function assertAlive(spring: SpringState)
	if spring._isDestroyed then
		error("SpringModule: a mola já foi destruída", 3)
	end
end

local function assertParameters(frequency: number, dampingRatio: number)
	if
		type(frequency) ~= "number"
		or not SpringValueModule.isFinite(frequency)
		or frequency <= 0
	then
		error(`SpringModule: Frequency deve ser maior que zero (recebido {frequency})`, 3)
	end

	if
		type(dampingRatio) ~= "number"
		or not SpringValueModule.isFinite(dampingRatio)
		or dampingRatio < 0
	then
		error(`SpringModule: DampingRatio não pode ser negativo (recebido {dampingRatio})`, 3)
	end
end

function Spring.Bind(self: SpringState, callback: (value: any) -> ())
	assertAlive(self)
	self._callback = callback
end

function Spring.SetTarget(self: SpringState, target: unknown)
	assertAlive(self)
	self._target = SpringValueModule.toComponents(target, self._kind)
	refreshRest(self)
end

function Spring.Impulse(self: SpringState, velocity: unknown)
	assertAlive(self)

	for index, component in SpringValueModule.toComponents(velocity, self._kind) do
		self._velocity[index] += component
	end

	refreshRest(self)
end

function Spring.SetPosition(self: SpringState, position: unknown)
	assertAlive(self)

	local components = SpringValueModule.toComponents(position, self._kind)
	local hasChanged = false
	for index, component in components do
		hasChanged = hasChanged or self._position[index] ~= component
	end

	self._position = components
	self._velocity = table.create(#components, 0)
	refreshRest(self)

	if hasChanged then
		notify(self)
	end
end

function Spring.Configure(self: SpringState, parameters: SpringParameters)
	assertAlive(self)

	local frequency = if parameters.Frequency == nil then self._frequency else parameters.Frequency
	local dampingRatio = if parameters.DampingRatio == nil
		then self._dampingRatio
		else parameters.DampingRatio
	assertParameters(frequency, dampingRatio)

	self._frequency = frequency
	self._dampingRatio = dampingRatio
end

function Spring.GetPosition(self: SpringState): any
	assertAlive(self)
	return SpringValueModule.fromComponents(self._kind, self._position)
end

function Spring.IsAtRest(self: SpringState): boolean
	assertAlive(self)
	return self._isAtRest
end

function Spring.Step(self: SpringState, deltaTime: number)
	assertAlive(self)

	if not self._isManual then
		error("SpringModule: Step só pode ser usado com Manual = true", 2)
	end

	if
		type(deltaTime) ~= "number"
		or not SpringValueModule.isFinite(deltaTime)
		or deltaTime < 0
	then
		error(`SpringModule: deltaTime inválido ({deltaTime})`, 2)
	end

	if deltaTime == 0 or self._isAtRest then
		return
	end

	advance(self, deltaTime)
end

function Spring.Destroy(self: SpringState)
	if self._isDestroyed then
		return
	end

	self._isDestroyed = true
	self._callback = nil
	setActive(self, false)
end

local SpringModule = {}

function SpringModule.new<T>(initialValue: T, options: SpringOptions?): Spring<T>
	local settings: SpringOptions = options or {}
	local defaults = SpringConfig.DefaultPreset
	local frequency = if settings.Frequency == nil then defaults.Frequency else settings.Frequency
	local dampingRatio = if settings.DampingRatio == nil
		then defaults.DampingRatio
		else settings.DampingRatio
	assertParameters(frequency, dampingRatio)

	local components, kind = SpringValueModule.toComponents(initialValue)

	local self = setmetatable({
		_kind = kind,
		_position = components,
		_velocity = table.create(#components, 0),
		_target = table.clone(components),
		_frequency = frequency,
		_dampingRatio = dampingRatio,
		_isManual = settings.Manual == true,
		_isAtRest = true,
		_isDestroyed = false,
	}, Spring)

	return (self :: any) :: Spring<T>
end

return table.freeze(SpringModule)
