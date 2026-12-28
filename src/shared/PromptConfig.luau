--!strict
-- O que vale para os prompts do jogo. Tempos em segundos.

local PromptConfig = {
	-- De quanto em quanto se escolhe o prompt mais próximo entre os da mesma tecla
	NearestUpdateInterval = 0.1,
}

return table.freeze(PromptConfig)
