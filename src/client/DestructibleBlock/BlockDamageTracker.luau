--!strict
-- Reação de cada bloco e construção ao dano, prevista no tiro próprio ou vinda da vida replicada. Guarda o dano
-- previsto e ainda não confirmado, para o bloco não quicar duas vezes pelo mesmo tiro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockReaction = require(script.Parent.BlockReaction)

-- expiresAt em os.clock(): um tiro que o server recusou não pode engolir o quique de outro
type Prediction = { damage: number, expiresAt: number }

type Watch = {
	connection: RBXScriptConnection,
	health: number,
	reaction: BlockReaction.BlockReaction?,
	predictions: { Prediction }, -- da mais antiga para a mais nova
}

local watches: { [Instance]: Watch } = {}

local BlockDamageTracker = {}

local function getReaction(block: BasePart, watch: Watch): BlockReaction.BlockReaction
	local reaction = watch.reaction or BlockReaction.new(block)
	watch.reaction = reaction

	return reaction
end

local function showDamage(block: BasePart, watch: Watch): BlockReaction.BlockReaction
	local reaction = getReaction(block, watch)
	reaction:setDamage(1 - watch.health / BlockHealthModule.getMaxHealth(block))

	return reaction
end

local function discardExpired(watch: Watch)
	local now = os.clock()
	while watch.predictions[1] and watch.predictions[1].expiresAt <= now do
		table.remove(watch.predictions, 1)
	end
end

local function getPredictedDamage(watch: Watch): number
	discardExpired(watch)

	local total = 0
	for _, prediction in watch.predictions do
		total += prediction.damage
	end

	return total
end

-- Abate do saldo uma queda de vida e retorna o que não tinha sido previsto. Conta dano, e não
-- eventos, porque duas quedas podem chegar em uma só mudança
local function consumePredictions(watch: Watch, damage: number): number
	discardExpired(watch)

	local remaining = damage
	while remaining > 0 and watch.predictions[1] do
		local prediction = watch.predictions[1]
		local consumed = math.min(prediction.damage, remaining)
		prediction.damage -= consumed
		remaining -= consumed

		if prediction.damage <= 0 then
			table.remove(watch.predictions, 1)
		end
	end

	return remaining
end

local function onHealthChanged(block: BasePart, watch: Watch)
	local health = BlockHealthModule.getHealth(block)
	local damage = watch.health - health
	watch.health = health
	if damage <= 0 then
		-- A construção regenera, e o vermelho diminui junto
		if damage < 0 then
			showDamage(block, watch)
		end
		return
	end

	local unpredictedDamage = consumePredictions(watch, damage)
	-- Na quebra não há quique nem vermelho: quem aparece é o pop
	if health <= 0 then
		return
	end

	local reaction = showDamage(block, watch)
	if unpredictedDamage > 0 then
		reaction:play()
	end
end

-- Um tiro em uma faixa do monte: o bloco recortado já chega danificado, sem mudança de vida
local function isFreshlyCarved(block: BasePart): boolean
	local carvedAt = block:GetAttribute(BlockConfig.Mound.CarvedAtAttribute) :: number?

	return carvedAt ~= nil
		and workspace:GetServerTimeNow() - carvedAt < BlockConfig.Mound.CarveReactionWindow
end

-- O quique de um tiro próprio, sem esperar o server. O vermelho espera a vida replicada
function BlockDamageTracker.predictHit(block: BasePart, damage: number)
	local watch = watches[block]
	if not watch then
		return
	end

	local remainingHealth = watch.health - getPredictedDamage(watch)
	table.insert(watch.predictions, {
		damage = damage,
		expiresAt = os.clock() + BlockConfig.PredictionLifetime,
	})

	-- O tiro que quebra não quica
	if remainingHealth > damage then
		getReaction(block, watch):play()
	end
end

-- O tranco sem dano, como o do reparo. strength é a fração do de um golpe
function BlockDamageTracker.knock(block: BasePart, strength: number)
	local watch = watches[block]
	if watch then
		getReaction(block, watch):play(strength)
	end
end

function BlockDamageTracker.watch(block: Instance)
	if not block:IsA("BasePart") or watches[block] then
		return
	end

	local watch: Watch
	local signal = block:GetAttributeChangedSignal(BlockConfig.HealthAttribute)
	watch = {
		health = BlockHealthModule.getHealth(block),
		predictions = {},
		connection = signal:Connect(function()
			onHealthChanged(block, watch)
		end),
	}
	watches[block] = watch

	-- Quem entra depois também vê o dano que o bloco já sofreu
	if watch.health < BlockHealthModule.getMaxHealth(block) then
		local reaction = showDamage(block, watch)
		if isFreshlyCarved(block) then
			reaction:play()
		end
	end
end

function BlockDamageTracker.unwatch(block: Instance)
	local watch = watches[block]
	if not watch then
		return
	end

	watches[block] = nil
	watch.connection:Disconnect()
	if watch.reaction then
		watch.reaction:Destroy()
	end
end

return table.freeze(BlockDamageTracker)
