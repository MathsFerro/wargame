--!strict
-- Compensação de atraso: guarda onde cada personagem esteve há pouco e testa o tiro de um jogador
-- contra o que ele via ao atirar. Ninguém é movido: o raio é levado ao referencial atual do alvo.
-- Paredes, blocos e construções valem como estão agora.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local config = WeaponConfig.Server.LagCompensation

-- Do centro do corpo até a ponta mais distante dele, para só testar quem está perto do raio
local BODY_REACH = 6

type Sample = { time: number, cframe: CFrame }
type Rewound = {
	character: Model,
	-- Leva um ponto de onde o alvo estava para onde ele está agora
	toPresent: CFrame,
	pastPosition: Vector3,
}

local histories: { [Model]: { Sample } } = {}

local ShotRewind = {}

local function findRoot(character: Model): BasePart?
	local root = character:FindFirstChild("HumanoidRootPart")

	return if root and root:IsA("BasePart") then root else nil
end

local function record(now: number)
	local seen: { [Model]: boolean } = {}
	for _, character in CharacterLookupModule.findAll() do
		local root = findRoot(character)
		if root then
			seen[character] = true
			local samples = histories[character] or {}
			histories[character] = samples
			table.insert(samples, { time = now, cframe = root.CFrame })
			-- A mais antiga que fica é a última que já cobre a janela toda
			while samples[2] and now - samples[2].time >= config.MaxRewind do
				table.remove(samples, 1)
			end
		end
	end

	for character in histories do
		if not seen[character] then
			histories[character] = nil
		end
	end
end

-- Onde a raiz estava no instante pedido, entre as duas amostras em volta dele
local function findPastCFrame(samples: { Sample }, time: number): CFrame
	for index = #samples, 1, -1 do
		local older = samples[index]
		if older.time <= time then
			local newer = samples[index + 1]
			if not newer then
				return older.cframe
			end

			local alpha = (time - older.time) / (newer.time - older.time)

			return older.cframe:Lerp(newer.cframe, alpha)
		end
	end

	return samples[1].cframe
end

-- Quanto atrás está o que o jogador via quando o tiro dele chegou. Medido pelo server
function ShotRewind.getDelay(player: Player): number
	if not config.IsEnabled then
		return 0
	end

	return math.min(player:GetNetworkPing() + config.InterpolationDelay, config.MaxRewind)
end

-- Quanto o personagem andou nos últimos `delay` segundos, como o server viu
function ShotRewind.getDrift(character: Model, delay: number): number
	local samples = histories[character]
	local root = findRoot(character)
	if not samples or not root then
		return 0
	end

	return (root.Position - findPastCFrame(samples, os.clock() - delay).Position).Magnitude
end

local function findRewound(shooterCharacter: Model, delay: number): { Rewound }
	local time = os.clock() - delay
	local rewound: { Rewound } = {}
	for character, samples in histories do
		local root = findRoot(character)
		if character ~= shooterCharacter and root and character:IsDescendantOf(workspace) then
			local past = findPastCFrame(samples, time)
			table.insert(rewound, {
				character = character,
				toPresent = root.CFrame * past:Inverse(),
				pastPosition = past.Position,
			})
		end
	end

	return rewound
end

local function isNearRay(position: Vector3, origin: Vector3, displacement: Vector3): boolean
	local direction = displacement.Unit
	local along = math.clamp((position - origin):Dot(direction), 0, displacement.Magnitude)

	return (position - (origin + direction * along)).Magnitude <= BODY_REACH
end

-- Como o ShotRayModule.trace, com os personagens onde estavam há `delay` segundos
function ShotRewind.trace(
	shooterCharacter: Model,
	origin: Vector3,
	displacement: Vector3,
	delay: number
): ShotRayModule.Trace
	local rewound = findRewound(shooterCharacter, delay)
	local characters: { Instance } = {}
	for _, target in rewound do
		table.insert(characters, target.character)
	end

	local trace = ShotRayModule.trace(shooterCharacter, origin, displacement, characters)
	local nearest = (trace.EndPoint - origin).Magnitude

	for _, target in rewound do
		if not isNearRay(target.pastPosition, origin, displacement) then
			continue
		end

		local result = ShotRayModule.castCharacter(
			target.character,
			target.toPresent * origin,
			target.toPresent:VectorToWorldSpace(displacement)
		)
		if result and result.Distance < nearest then
			nearest = result.Distance
			trace = {
				Part = result.Instance,
				EndPoint = origin + displacement.Unit * result.Distance,
				Normal = target.toPresent:Inverse():VectorToWorldSpace(result.Normal),
				Surface = "Character",
			}
		end
	end

	return trace
end

function ShotRewind.init()
	RunService.Heartbeat:Connect(function()
		record(os.clock())
	end)
end

return table.freeze(ShotRewind)
