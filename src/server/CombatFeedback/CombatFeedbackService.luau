--!strict
-- Quem fica sabendo de um acerto em personagem, igual para as armas e a pá.

local Players = game:GetService("Players")

-- Um dano que o server já aplicou
export type Hit = {
	Target: Model,
	Position: Vector3, -- ponto atingido
	Damage: number, -- o que de fato saiu, somando escudo e vida
	IsHeadshot: boolean,
	IsElimination: boolean,
	IsShielded: boolean, -- o alvo ainda tem escudo depois do golpe
	HasBrokenShield: boolean,
}

export type DamageReport = {
	Attacker: Player,
	Damage: number,
	AttackerPosition: Vector3, -- no momento do acerto
}

export type Observer = {
	onHitConfirmed: (attacker: Player, hit: Hit) -> (),
	onDamageTaken: (victim: Player, report: DamageReport) -> (),
}

local observer: Observer? = nil

local CombatFeedbackService = {}

function CombatFeedbackService.setObserver(newObserver: Observer)
	observer = newObserver
end

function CombatFeedbackService.reportHit(attacker: Player, hit: Hit)
	local current = observer
	if not current then
		return
	end

	current.onHitConfirmed(attacker, hit)

	local victim = Players:GetPlayerFromCharacter(hit.Target)
	local attackerCharacter = attacker.Character
	if victim and attackerCharacter then
		current.onDamageTaken(victim, {
			Attacker = attacker,
			Damage = hit.Damage,
			AttackerPosition = attackerCharacter:GetPivot().Position,
		})
	end
end

return table.freeze(CombatFeedbackService)
