--!strict
-- Quem fica sabendo de um acerto em personagem, igual para as armas e a pá.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

type Participant = ParticipantModule.Participant

-- Um dano que o server já aplicou
export type Hit = {
	Target: Model,
	Position: Vector3, -- ponto atingido
	Damage: number, -- o que de fato saiu, somando escudo e vida
	IsHeadshot: boolean,
	IsElimination: boolean,
	IsShielded: boolean, -- o alvo ainda tem escudo depois do golpe
	HasBrokenShield: boolean,
	Origin: Vector3?, -- de onde veio o dano, se não foi do atacante (explosão)
	IsSilent: boolean?, -- sem marcador nem som: outro acerto do mesmo golpe já os dá
}

export type DamageReport = {
	Attacker: Participant?, -- nil sem direção a mostrar, como no arame farpado
	Damage: number,
	AttackerPosition: Vector3?, -- no momento do acerto
}

export type Observer = {
	onHitConfirmed: (attacker: Player, hit: Hit) -> (),
	onDamageTaken: (victim: Player, report: DamageReport) -> (),
	onElimination: (attacker: Player, target: Model, isHeadshot: boolean) -> (),
}

local observer: Observer? = nil

local CombatFeedbackService = {}

function CombatFeedbackService.setObserver(newObserver: Observer)
	observer = newObserver
end

-- Dano sem acerto de quem o causou: só a vítima fica sabendo. Sem origem, sem direção
function CombatFeedbackService.reportDamageTaken(
	victim: Player,
	damage: number,
	attacker: Player?,
	origin: Vector3?
)
	if observer then
		observer.onDamageTaken(
			victim,
			{ Damage = damage, Attacker = attacker, AttackerPosition = origin }
		)
	end
end

-- Eliminação sem marcador nem número de dano
function CombatFeedbackService.reportElimination(attacker: Player, target: Model)
	if observer then
		observer.onElimination(attacker, target, false)
	end
end

-- Um bot não recebe a confirmação do próprio acerto, mas a vítima dele fica sabendo do dano
function CombatFeedbackService.reportHit(attacker: Participant, hit: Hit)
	local current = observer
	if not current then
		return
	end

	if attacker:IsA("Player") then
		current.onHitConfirmed(attacker, hit)
	end

	local victim = Players:GetPlayerFromCharacter(hit.Target)
	local attackerCharacter = ParticipantModule.getCharacter(attacker)
	local origin = hit.Origin
		or (if attackerCharacter then attackerCharacter:GetPivot().Position else nil)
	if victim and origin then
		current.onDamageTaken(victim, {
			Attacker = attacker,
			Damage = hit.Damage,
			AttackerPosition = origin,
		})
	end
end

local function getPriority(hit: Hit): number
	if hit.IsElimination then
		return 4
	end
	if hit.HasBrokenShield then
		return 3
	end
	if hit.IsShielded then
		return 2
	end

	return if hit.IsHeadshot then 1 else 0
end

-- Vários alvos no mesmo golpe: um número de dano por alvo, mas um só marcador e som, os do
-- acerto mais importante
function CombatFeedbackService.reportHits(attacker: Participant, hits: { Hit })
	table.sort(hits, function(first, second)
		return getPriority(first) > getPriority(second)
	end)

	for index, hit in hits do
		hit.IsSilent = index > 1
		CombatFeedbackService.reportHit(attacker, hit)
	end
end

return table.freeze(CombatFeedbackService)
