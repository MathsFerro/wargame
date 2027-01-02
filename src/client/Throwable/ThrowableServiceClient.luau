--!strict
-- Comunicação dos arremessáveis com o server e a cópia das unidades que restam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local throwItem = events:WaitForChild("ThrowItem") :: RemoteEvent
local countChanged = events:WaitForChild("ThrowableCountChanged") :: RemoteEvent
local thrown = events:WaitForChild("ThrowableThrown") :: RemoteEvent
local exploded = events:WaitForChild("ThrowableExploded") :: RemoteEvent

-- hasThrown: o aviso é de uma unidade gasta, e não da reposição do nascimento
type CountListener = (throwableId: string, hasThrown: boolean) -> ()

local counts: { [string]: number } = {}
local countListeners: { CountListener } = {}
local lastThrowTime = -math.huge

-- Uma só conexão, com o estado guardado: o server manda as unidades no nascimento, e quem se
-- conecta depois não receberia esse envio
countChanged.OnClientEvent:Connect(function(throwableId: string, count: number)
	local previous = counts[throwableId]
	counts[throwableId] = count
	local hasThrown = previous ~= nil and count < previous
	for _, listener in countListeners do
		task.spawn(listener, throwableId, hasThrown)
	end
end)

local ThrowableServiceClient = {}

function ThrowableServiceClient.throw(origin: Vector3, direction: Vector3)
	lastThrowTime = os.clock()
	throwItem:FireServer(origin, direction)
end

-- Quanto falta para o gesto do último arremesso acabar
function ThrowableServiceClient.getThrowTimeLeft(): number
	return math.max(0, lastThrowTime + ThrowableConfig.Animation.Duration - os.clock())
end

-- nil antes de o server informar
function ThrowableServiceClient.getCount(throwableId: string): number?
	return counts[throwableId]
end

function ThrowableServiceClient.onCountChanged(callback: CountListener)
	table.insert(countListeners, callback)
end

function ThrowableServiceClient.onThrown(callback: (flight: ThrowableConfig.Flight) -> ())
	thrown.OnClientEvent:Connect(callback)
end

-- Fim de um voo. position nil: o arremessável sumiu sem explodir nem abrir
function ThrowableServiceClient.onExploded(callback: (
	flightId: number,
	position: Vector3?,
	throwableId: string
) -> ())
	exploded.OnClientEvent:Connect(callback)
end

return table.freeze(ThrowableServiceClient)
