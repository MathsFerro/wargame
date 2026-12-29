--!strict
-- Valores da pá. O server é quem aplica; o client só usa para mirar e limitar os envios.
local ShovelConfig = {
	ToolName = "Shovel",
	SwingInterval = 0.3,
	Range = 12,
	Damage = 20, -- em inimigo, sem bônus na cabeça
	DrawDuration = 0.25, -- tempo de saque: após a pá aparecer, ainda não golpeia

	-- Tolerâncias do server
	SwingIntervalTolerance = 0.05, -- adiantamento aceito em um golpe, em segundos
	RangeTolerance = 1, -- atraso de rede na posição do personagem
	CharacterRangeTolerance = 3, -- o alvo se move, e a distância é até o centro da peça
	HitPointTolerance = 0.5, -- o bloco muda de tamanho no client durante a reação
	AimRayOvershoot = 0.5, -- quanto o raio de visão passa do ponto atingido
	DrawTolerance = 0.05, -- adiantamento aceito no fim do saque, em segundos

	-- Contorno no bloco que o golpe atingiria
	TargetHighlight = table.freeze({
		OutlineColor = Color3.fromRGB(255, 255, 255),
		OutlineTransparency = 0,
		FillTransparency = 1, -- só o contorno
		DepthMode = Enum.HighlightDepthMode.Occluded,
		BlockLineThickness = 0.04, -- arestas do bloco mirado, em studs
		-- Folga da peça invisível que marca a célula mirada em uma faixa do monte
		CellMarkerMargin = 0.04,
	}),

	-- Aparência provisória, com posições relativas ao cabo
	-- Cabo visto do ponto de pega, a 1 stud do fim: deitado, com a lâmina à frente
	HoldFrame = CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, 1, 0),
	Handle = table.freeze({
		Size = Vector3.new(0.25, 2.6, 0.25),
		Color = Color3.fromRGB(120, 82, 48),
	}),
	Blade = table.freeze({
		Size = Vector3.new(0.9, 1.1, 0.15),
		Offset = CFrame.new(0, 1.8, 0),
		Color = Color3.fromRGB(110, 115, 125),
	}),
}

return table.freeze(ShovelConfig)
