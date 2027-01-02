--!strict
-- Regras de contagem das estatísticas. Quem conta é sempre o server.
local StatsConfig = {
	MinAssistDamage = 25, -- dano mínimo na vítima para a assistência
	AssistWindow = 10, -- segundos antes da morte em que o dano vale
	-- Fração da vida máxima da vítima a partir da qual a assistência vale inteira; abaixo dela, os pontos
	-- são proporcionais ao dano
	FullAssistShare = 0.9,
}

return table.freeze(StatsConfig)
