--!strict
-- Times, regras de entrada e troca, respawn e aparência dos aliados.

local TeamConfig = {
	-- Os nomes precisam ser os dos Teams declarados em default.project.json
	Teams = table.freeze({
		table.freeze({ Name = "Blue", Color = BrickColor.new("Bright blue") }),
		table.freeze({ Name = "Red", Color = BrickColor.new("Bright red") }),
	}),
	MaxPlayersPerTeam = 15,
	-- Vantagem máxima, já contando quem entra, para ainda seguir um amigo
	MaxFriendAdvantage = 2,
	-- Quantos jogadores a menos o outro time precisa ter para liberar a troca
	MinSwitchDifference = 2,
	FriendQueryTimeout = 5, -- segundos
	SpawnProtectionDuration = 3, -- segundos
	RespawnDelay = 5, -- segundos
	SwitchRequestCooldown = 1, -- segundos entre pedidos de troca
	IsSwitchButtonVisible = false,
	-- Só a borda, na cor do time, sem atravessar paredes
	AllyHighlight = table.freeze({
		OutlineTransparency = 0,
		FillTransparency = 1,
		DepthMode = Enum.HighlightDepthMode.Occluded,
	}),
}

return table.freeze(TeamConfig)
