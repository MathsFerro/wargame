--!strict
-- Caixa de Terra: estoque, terra por golpe, visual e reação ao golpe. A queda e a destruição
-- estão no DeployableBoxConfig. Distâncias em studs.

local UiConfig = require(script.Parent.UiConfig)

local DirtBoxConfig = {
	Tag = "DirtBox",
	FolderName = "DirtBoxes",
	ModelName = "DirtBox", -- a malha "DirtBox/Body" do ItemMeshConfig
	StockAttribute = "Stock", -- terra que resta, escrita só pelo server

	Stock = 200,
	DirtPerHit = 1, -- o que sai do estoque por golpe; com o passe de terra em dobro, o jogador recebe mais

	-- Volume em volta do ponto golpeado em que os pedacinhos nascem
	DebrisSourceSize = Vector3.new(1.875, 1.875, 1.875),
	DebrisMaxDistance = 100, -- da câmera; mais longe que isso não nascem

	-- A mola vai de 0 (caixa original) a 1 (encolhida). Só o client de quem bate a usa
	HitSpring = table.freeze({
		Frequency = 4,
		DampingRatio = 0.4,
		Impulse = 22,
		Shrink = 0.2, -- quanto a caixa encolhe com a mola em 1
		MinScale = 0.82,
		MaxScale = 1.06,
	}),

	-- Studs a partir da câmera em que o ícone e a barra de vida da caixa somem
	BillboardMaxDistance = 50,

	-- Cubo de terra sobre a caixa, visto só pelo time do dono. Tamanho fixo na tela, em pixels
	Icon = table.freeze({
		Size = 30,
		Height = 2.4, -- acima do corpo da caixa
	}),

	-- Terra que resta ("200/200"), em cima do cubo. Medidas em pixels
	StockText = table.freeze({
		Width = 64,
		Height = 14,
		Font = UiConfig.Font,
		Color = Color3.fromRGB(255, 255, 255),
		StrokeColor = Color3.fromRGB(20, 20, 24),
		StrokeThickness = 1.5,
	}),
}

return table.freeze(DirtBoxConfig)
