--!strict
-- Regras de contagem das estatísticas. Quem conta é sempre o server.
local StatsConfig = {
	MinAssistDamage = 25, -- dano mínimo na vítima para a assistência
	AssistWindow = 10, -- segundos antes da morte em que o dano vale
}

return table.freeze(StatsConfig)
