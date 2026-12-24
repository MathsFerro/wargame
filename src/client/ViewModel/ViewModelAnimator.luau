--!strict
-- Animações de equipar, golpear e recarregar de um item, conforme a config dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

-- Uma mola para o deslocamento e outra para a rotação
type Channel = {
	offset: SpringModule.Spring<Vector3>,
	rotation: SpringModule.Spring<Vector3>,
}

type State = {
	_animations: ViewModelConfig.Animations,
	_channels: { Channel }, -- na ordem em que as transformações se compõem
	_swing: Channel?,
	_swingThread: thread?,
	_reload: Channel?,
	_reloadThread: thread?,
}

local ViewModelAnimator = {}
ViewModelAnimator.__index = ViewModelAnimator

export type ViewModelAnimator = typeof(setmetatable({} :: State, ViewModelAnimator))

local function createChannel(settings: ViewModelConfig.SpringSettings): Channel
	local options: SpringModule.SpringOptions = {
		Frequency = settings.Frequency,
		DampingRatio = settings.DampingRatio,
		Manual = true,
	}

	return {
		offset = SpringModule.new(Vector3.zero, options),
		rotation = SpringModule.new(Vector3.zero, options),
	}
end

local function setTarget(channel: Channel, offset: Vector3, rotation: Vector3)
	channel.offset:SetTarget(offset)
	channel.rotation:SetTarget(rotation)
end

local function getChannelCFrame(channel: Channel): CFrame
	local rotation = channel.rotation:GetPosition()

	return CFrame.new(channel.offset:GetPosition())
		* CFrame.Angles(rotation.X, rotation.Y, rotation.Z)
end

-- Já nasce tocando a animação de equipar
function ViewModelAnimator.new(animations: ViewModelConfig.Animations): ViewModelAnimator
	local equip = createChannel(animations.Equip.Spring)
	equip.offset:SetPosition(animations.Equip.Offset)
	equip.rotation:SetPosition(animations.Equip.Rotation)
	setTarget(equip, Vector3.zero, Vector3.zero)

	local reload = if animations.Reload then createChannel(animations.Reload.Spring) else nil
	local swing = if animations.Swing then createChannel(animations.Swing.Spring) else nil
	local channels = { equip }
	if reload then
		table.insert(channels, reload)
	end
	if swing then
		table.insert(channels, swing)
	end

	return setmetatable({
		_animations = animations,
		_channels = channels,
		_swing = swing,
		_swingThread = nil :: thread?,
		_reload = reload,
		_reloadThread = nil :: thread?,
	}, ViewModelAnimator)
end

local function stopSwingThread(self: ViewModelAnimator)
	if self._swingThread then
		task.cancel(self._swingThread)
		self._swingThread = nil
	end
end

function ViewModelAnimator.swing(self: ViewModelAnimator)
	local swing = self._animations.Swing
	local channel = self._swing
	if not swing or not channel then
		return
	end

	stopSwingThread(self)
	channel.offset:SetPosition(swing.StartOffset)
	channel.rotation:SetPosition(swing.StartRotation)
	setTarget(channel, swing.PeakOffset, swing.PeakRotation)

	self._swingThread = task.delay(swing.RiseDuration, function()
		self._swingThread = nil
		setTarget(channel, Vector3.zero, Vector3.zero)
	end)
end

local function stopReloadThread(self: ViewModelAnimator)
	if self._reloadThread then
		task.cancel(self._reloadThread)
		self._reloadThread = nil
	end
end

function ViewModelAnimator.cancelReload(self: ViewModelAnimator)
	stopReloadThread(self)
	if self._reload then
		setTarget(self._reload, Vector3.zero, Vector3.zero)
	end
end

function ViewModelAnimator.reload(self: ViewModelAnimator, duration: number)
	local reload = self._animations.Reload
	local channel = self._reload
	if not reload or not channel or duration <= reload.ReturnDuration then
		return
	end

	stopReloadThread(self)
	setTarget(channel, reload.Offset, reload.Rotation)

	self._reloadThread = task.delay(duration - reload.ReturnDuration, function()
		self._reloadThread = nil
		setTarget(channel, Vector3.zero, Vector3.zero)
	end)
end

function ViewModelAnimator.step(self: ViewModelAnimator, deltaTime: number)
	for _, channel in self._channels do
		channel.offset:Step(deltaTime)
		channel.rotation:Step(deltaTime)
	end
end

function ViewModelAnimator.getCFrame(self: ViewModelAnimator): CFrame
	local cframe = CFrame.identity
	for _, channel in self._channels do
		cframe *= getChannelCFrame(channel)
	end

	return cframe
end

function ViewModelAnimator.Destroy(self: ViewModelAnimator)
	stopReloadThread(self)
	stopSwingThread(self)

	for _, channel in self._channels do
		channel.offset:Destroy()
		channel.rotation:Destroy()
	end
end

return ViewModelAnimator
