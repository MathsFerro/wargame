--!strict
-- De quem é a vez de atirar em cada jogador: o limite de bots protege quem enfrenta muitos ao mesmo
-- tempo. Um bot como alvo não tem limite, e por isso não passa por aqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)

local MAX_BOTS = BotCombatConfig.Target.MaxBotsPerPlayer
local MARGIN = BotCombatConfig.Target.ClaimMargin

-- O pedido de um bot, que o mantém atualizado. A própria tabela o identifica
export type Claim = {
	distance: number, -- até o jogador
	isProvoked: boolean, -- ferido por ele há pouco
	isBlocked: boolean, -- há tempo demais sem linha de tiro
}

local claims: { [Player]: { Claim } } = {}

local BotClaims = {}

-- A folga impede que dois bots lado a lado fiquem tomando a vez um do outro
local function beats(first: Claim, second: Claim): boolean
	-- Quem não consegue atirar não pode segurar a vez
	if first.isBlocked ~= second.isBlocked then
		return second.isBlocked
	end
	if first.isProvoked ~= second.isProvoked then
		return first.isProvoked
	end

	return first.distance + MARGIN < second.distance
end

-- Quem perderia a vez para este pedido. nil se todos ficam
local function findBeaten(held: { Claim }, claim: Claim): number?
	local beatenIndex: number? = nil
	for index, other in held do
		if beats(claim, other) and (not beatenIndex or not beats(other, held[beatenIndex])) then
			beatenIndex = index
		end
	end

	return beatenIndex
end

function BotClaims.canClaim(player: Player, claim: Claim): boolean
	local held = claims[player]

	return not held or #held < MAX_BOTS or findBeaten(held, claim) ~= nil
end

-- Retorna se a vez é dele, nova ou de antes. Com todas ocupadas, toma a de um bot sem linha de tiro,
-- mais longe ou que o jogador não feriu, que a descobre perdida no próximo pedido
function BotClaims.tryClaim(player: Player, claim: Claim): boolean
	local held = claims[player] or {}
	if table.find(held, claim) then
		return true
	end

	if #held >= MAX_BOTS then
		local beatenIndex = findBeaten(held, claim)
		if not beatenIndex then
			return false
		end
		table.remove(held, beatenIndex)
	end
	table.insert(held, claim)
	claims[player] = held

	return true
end

-- Sem efeito se a vez não é dele
function BotClaims.release(player: Player, claim: Claim)
	local held = claims[player]
	local index = if held then table.find(held, claim) else nil
	if not held or not index then
		return
	end

	table.remove(held, index)
	if #held == 0 then
		claims[player] = nil
	end
end

return table.freeze(BotClaims)
