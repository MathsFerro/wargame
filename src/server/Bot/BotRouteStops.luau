--!strict
-- As paradas de uma viagem por uma faixa, nos dois sentidos e nos dois lados do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)

type Rows = { BotNavigationConfig.Row }

export type Stop = {
	read z: number,
	read avoidsJumps: boolean, -- no trecho até ela
}

local BotRouteStops = {}

local function listPositions(rows: Rows, heading: number): { number }
	local positions = { 0 }
	for _, row in rows do
		table.insert(positions, row.Distance)
		table.insert(positions, -row.Distance)
	end
	table.sort(positions, function(first, second)
		return first * heading < second * heading
	end)

	return positions
end

-- Depende do lado de onde se chega: a mesma parada fica entre dois trechos diferentes
local function createStop(rows: Rows, z: number, heading: number): Stop
	-- Um pouco antes dela, para cair no trecho que acaba ali
	local distance = math.abs(z - heading)
	for _, row in rows do
		if row.Distance < distance then
			return { z = z, avoidsJumps = row.AvoidsJumps == true }
		end
	end

	return { z = z, avoidsJumps = false }
end

-- As paradas entre uma posição e outra, em Z, e o sentido da viagem. Com um destino, ele é a última. Sem
-- destino, a viagem acaba na última parada antes do meio
function BotRouteStops.plan(rows: Rows, fromZ: number, destinationZ: number?): ({ Stop }, number)
	local toZ = destinationZ or 0
	local heading = if toZ >= fromZ then 1 else -1
	local stops: { Stop } = {}
	for _, z in listPositions(rows, heading) do
		if z * heading > fromZ * heading and z * heading < toZ * heading then
			table.insert(stops, createStop(rows, z, heading))
		end
	end
	if destinationZ then
		table.insert(stops, createStop(rows, destinationZ, heading))
	end

	return stops, heading
end

return table.freeze(BotRouteStops)
