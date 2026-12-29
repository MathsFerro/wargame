--!strict
-- Barra de XP em duas camadas: a prévia transparente mostra na hora até onde o ganho vai, e o
-- preenchimento avança suavemente até ela depois de uma pausa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local config = ProgressionConfig.Widget.Bar

type State = {
	_fill: SpringModule.Spring<number>,
	_preview: Frame,
	_fillThread: thread?,
	_onFull: (() -> ())?,
}

local ProgressionBar = {}
ProgressionBar.__index = ProgressionBar

export type ProgressionBar = typeof(setmetatable({} :: State, ProgressionBar))

local function resize(frame: Frame, fraction: number)
	frame.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
end

function ProgressionBar.new(fill: Frame, preview: Frame): ProgressionBar
	local self = setmetatable({
		_fill = SpringModule.new(0, config.FillSpring),
		_preview = preview,
		_fillThread = nil :: thread?,
		_onFull = nil :: (() -> ())?,
	}, ProgressionBar)

	self._fill:Bind(function(fraction)
		resize(fill, fraction)

		local onFull = self._onFull
		if onFull and fraction >= config.FullFraction then
			self._onFull = nil
			onFull()
		end
	end)

	return self
end

-- Cancela o avanço agendado e o aviso de barra cheia
function ProgressionBar.stop(self: ProgressionBar)
	if self._fillThread then
		task.cancel(self._fillThread)
		self._fillThread = nil
	end
	self._onFull = nil
end

-- Salta para o valor, sem animação
function ProgressionBar.setPosition(self: ProgressionBar, fraction: number)
	self:stop()
	resize(self._preview, fraction)
	self._fill:SetTarget(fraction)
	self._fill:SetPosition(fraction)
end

function ProgressionBar.animateTo(self: ProgressionBar, fraction: number)
	resize(self._preview, fraction)

	if self._fillThread then
		task.cancel(self._fillThread)
	end
	self._fillThread = task.delay(config.FillDelay, function()
		self._fillThread = nil
		self._fill:SetTarget(fraction)
	end)
end

-- Enche até o fim e avisa quando o preenchimento chega lá
function ProgressionBar.animateToFull(self: ProgressionBar, onFull: () -> ())
	self._onFull = onFull
	self:animateTo(1)
end

function ProgressionBar.Destroy(self: ProgressionBar)
	self:stop()
	self._fill:Destroy()
end

return ProgressionBar
