--!strict
-- Giro dos canos que precisa se completar antes do tiro (Spin do WeaponConfig). O mesmo cálculo no
-- server, que o exige, e no client, que o segue: o progresso sai dos horários, sem laço por frame.

local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

export type State = {
	isOn: boolean,
	progress: number, -- de 0 (parado) a 1 (completo), em changedAt
	changedAt: number, -- em os.clock()
}

local SpinModule = {
	STOPPED = table.freeze({ isOn = false, progress = 0, changedAt = 0 }) :: State,
}

function SpinModule.getProgress(spin: WeaponConfig.Spin, state: State, now: number): number
	local elapsed = now - state.changedAt
	if state.isOn then
		return math.min(state.progress + elapsed / spin.UpDuration, 1)
	end

	return math.max(state.progress - elapsed / spin.DownDuration, 0)
end

-- Liga ou desliga a partir do ponto em que está
function SpinModule.setOn(spin: WeaponConfig.Spin, state: State, isOn: boolean, now: number): State
	return {
		isOn = isOn,
		progress = SpinModule.getProgress(spin, state, now),
		changedAt = now,
	}
end

-- speed em radianos por segundo
function SpinModule.advanceAngle(angle: number, speed: number, deltaTime: number): number
	return (angle + speed * deltaTime) % (math.pi * 2)
end

-- Giro em volta do eixo que passa por center, paralelo ao Z da arma
function SpinModule.getRotation(center: Vector3, angle: number): CFrame
	return CFrame.new(center) * CFrame.Angles(0, 0, angle) * CFrame.new(-center)
end

return table.freeze(SpinModule)
