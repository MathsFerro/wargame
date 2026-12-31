--!strict
-- Canos que giram enquanto a arma está em giro (BarrelSpin). Só na 1ª pessoa; nos personagens é o
-- BarrelSpinEffects.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpinModule = require(ReplicatedStorage.Shared.Modules.SpinModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelParts = require(script.Parent.ViewModelParts)

type State = {
	_barrelSpin: ViewModelConfig.BarrelSpin,
	_model: Model,
	_moving: { ViewModelParts.Moving },
	_angle: number, -- em radianos
}

local ViewModelSpin = {}
ViewModelSpin.__index = ViewModelSpin

export type ViewModelSpin = typeof(setmetatable({} :: State, ViewModelSpin))

-- O modelo precisa estar recém-montado, com o pivô na origem. nil se o item não tiver canos que
-- giram
function ViewModelSpin.new(item: ViewModelConfig.Item, model: Model): ViewModelSpin?
	local barrelSpin = item.BarrelSpin
	if not barrelSpin then
		return nil
	end

	return setmetatable({
		_barrelSpin = barrelSpin,
		_model = model,
		_moving = ViewModelParts.collect(model, barrelSpin.PartNames),
		_angle = 0,
	}, ViewModelSpin)
end

-- Chamar depois de posicionar o modelo com o PivotTo, que já leva os canos parados no ângulo em que
-- pararam
function ViewModelSpin.update(self: ViewModelSpin, deltaTime: number, progress: number)
	if progress <= 0 then
		return
	end

	self._angle = SpinModule.advanceAngle(self._angle, self._barrelSpin.Speed * progress, deltaTime)
	ViewModelParts.move(
		self._moving,
		self._model:GetPivot(),
		SpinModule.getRotation(self._barrelSpin.Center, self._angle)
	)
end

return ViewModelSpin
