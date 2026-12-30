--!strict
-- Times, regras de entrada e troca, respawn e identificação dos aliados.

local TeamConfig = {
	-- Os nomes precisam ser os dos Teams declarados em default.project.json
	Teams = table.freeze({
		table.freeze({
			Name = "Blue",
			Color = BrickColor.new("Bright blue"),
			HighlightColor = Color3.fromRGB(0, 110, 255),
			SpawnDirection = Vector3.zAxis, -- a base fica em -Z: nasce olhando para o centro
		}),
		table.freeze({
			Name = "Red",
			Color = BrickColor.new("Bright red"),
			HighlightColor = Color3.fromRGB(255, 30, 30),
			SpawnDirection = -Vector3.zAxis,
		}),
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
	-- Só o contorno, na cor forte do time, sem atravessar paredes
	AllyHighlight = table.freeze({
		OutlineTransparency = 0,
		FillTransparency = 1,
		DepthMode = Enum.HighlightDepthMode.Occluded,
	}),
	-- Losango sobre a cabeça dos aliados, através das paredes (valores iniciais)
	AllyMarker = table.freeze({
		Side = 7, -- pixels; o losango é um quadrado girado
		BoxSize = 14, -- pixels; precisa caber a diagonal e o contorno
		StrokeColor = Color3.fromRGB(20, 20, 20),
		StrokeThickness = 1,
		Height = 1.8, -- studs acima do centro da cabeça, para passar do capacete
		MaxDistance = 125, -- studs a partir da câmera
	}),
}

return table.freeze(TeamConfig)
