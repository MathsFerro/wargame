--!strict
-- Fantoches para testar o dano das armas. Não fazem parte do jogo publicado.

-- Centro do HumanoidRootPart, de frente para a base azul
local function faceSpawn(position: Vector3): CFrame
	return CFrame.lookAt(position, Vector3.new(0, position.Y, -360))
end

local TestDummyConfig = {
	IsEnabled = true,
	ResetDelay = 3, -- imortal: segundos sem levar dano até o total zerar e a vida voltar
	RespawnDelay = 3, -- mortal: segundos entre morrer e renascer
	Tag = "TestDummy", -- todos, para o server achar os fantoches
	-- Marcam o fantoche com time: o client o identifica e o server barra o fogo amigo
	TeamTag = "TeamDummy",
	TeamAttribute = "DummyTeam",

	-- Um por time, para haver um aliado seja qual for o time sorteado
	TeamDummies = table.freeze({
		table.freeze({
			Name = "BlueDummy",
			Title = "Blue Dummy",
			Team = "Blue",
			CFrame = faceSpawn(Vector3.new(-4, 3, -310)),
			MaxHealth = 100,
			CanDie = true,
		}),
		table.freeze({
			Name = "RedDummy",
			Title = "Red Dummy",
			Team = "Red",
			CFrame = faceSpawn(Vector3.new(6, 3, -310)),
			MaxHealth = 100,
			CanDie = true,
		}),
	}),

	Immortal = table.freeze({
		Name = "TestDummy",
		Title = "Test Dummy",
		CFrame = faceSpawn(Vector3.new(16, 3, -306)),
		-- Alta o bastante para nenhuma sequência de tiros zerar
		MaxHealth = 1_000_000,
		CanDie = false,
	}),
	Mortal = table.freeze({
		Name = "TargetDummy",
		Title = "Target Dummy",
		CFrame = faceSpawn(Vector3.new(-14, 3, -306)),
		MaxHealth = 100,
		CanDie = true,
	}),
	-- Fileira de cópias do mortal, lado a lado e centrada na frente da base azul, todas viradas para ela
	Row = table.freeze({
		Count = 10,
		Center = Vector3.new(0, 3, -290),
		Spacing = 4, -- studs entre os centros de dois vizinhos
	}),
}

return table.freeze(TestDummyConfig)
