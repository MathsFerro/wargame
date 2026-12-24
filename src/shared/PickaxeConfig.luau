--!strict
-- Valores da picareta. O server é quem aplica; o client só usa para mirar e limitar os envios.
local PickaxeConfig = {
	ToolName = "Pickaxe",
	Damage = 25,
	SwingInterval = 0.5,
	Range = 8,

	-- Tolerâncias do server
	SwingIntervalTolerance = 0.05, -- adiantamento aceito em um golpe, em segundos
	RangeTolerance = 1, -- atraso de rede na posição do personagem
	HitPointTolerance = 0.5, -- o bloco muda de tamanho no client durante a reação
	AimRayOvershoot = 0.5, -- quanto o raio de visão passa do ponto atingido

	-- Aparência provisória, com posições relativas ao cabo
	Grip = CFrame.new(0, -1, 0),
	Handle = table.freeze({
		Size = Vector3.new(0.25, 2.6, 0.25),
		Color = Color3.fromRGB(120, 82, 48),
	}),
	Head = table.freeze({
		Size = Vector3.new(0.3, 0.35, 1.8),
		Offset = CFrame.new(0, 1.2, 0),
		Color = Color3.fromRGB(110, 115, 125),
	}),
}

return table.freeze(PickaxeConfig)
