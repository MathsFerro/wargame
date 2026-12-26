--!strict
-- Caixa médica. As regras ainda estão no backlog; aqui só o que o pool usa.

local TeamConfig = require(script.Parent.TeamConfig)

local MedKitConfig = {
	-- Uma caixa por jogador, com o servidor cheio
	PoolSize = TeamConfig.MaxPlayersPerTeam * #TeamConfig.Teams,
	FolderName = "MedKits",
}

return table.freeze(MedKitConfig)
