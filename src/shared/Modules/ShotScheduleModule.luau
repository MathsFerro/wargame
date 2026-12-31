--!strict
-- Horário do próximo tiro, o mesmo cálculo no server, que o exige, e no client, que o segue. Quem
-- chama guarda os horários de cada arma.

local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

local ShotScheduleModule = {}

-- shotTime é o horário previsto do tiro que saiu. Retorna quando pode sair o seguinte.
-- Na arma de rajada, shotTimes recebe o tiro e guarda só os últimos, um por tiro da rajada: o
-- próximo espera também a vez da rajada que começou no mais antigo deles. Sem contar em qual tiro
-- da rajada se está, um tiro perdido na rede não tira o server de passo com o client
function ShotScheduleModule.addShot(
	weapon: WeaponConfig.Weapon,
	shotTimes: { number },
	shotTime: number
): number
	local nextShotTime = shotTime + 1 / weapon.FireRate
	local burst = weapon.Burst
	if not burst then
		return nextShotTime
	end

	table.insert(shotTimes, shotTime)
	if #shotTimes > burst.Count then
		table.remove(shotTimes, 1)
	end
	if #shotTimes < burst.Count then
		return nextShotTime
	end

	return math.max(nextShotTime, shotTimes[1] + 1 / burst.Rate)
end

return table.freeze(ShotScheduleModule)
