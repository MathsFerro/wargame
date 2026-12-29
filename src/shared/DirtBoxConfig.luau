--!strict
-- Caixa de Terra: estoque, terra por golpe e visual. A queda e a destruição estão no
-- DeployableBoxConfig; os pedacinhos, o som e o balanço, no DirtPileConfig. Distâncias em studs.

local DirtBoxConfig = {
	Tag = "DirtBox",
	FolderName = "DirtBoxes",
	ModelName = "DirtBox", -- em Shared.Models
	StockAttribute = "Stock", -- terra que resta, escrita só pelo server

	Stock = 150,
	DirtPerHit = 1,

	-- Studs a partir da câmera em que o ícone e a barra de vida da caixa somem
	BillboardMaxDistance = 50,

	-- Cubo de terra sobre a caixa, visto só pelo time do dono. Tamanho fixo na tela, em pixels
	Icon = table.freeze({
		Size = 30,
		Height = 2.4, -- acima do corpo da caixa
	}),

	-- Terra que resta ("150/150"), em cima do cubo. Medidas em pixels
	StockText = table.freeze({
		Width = 64,
		Height = 14,
		Font = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.Heavy,
			Enum.FontStyle.Normal
		),
		Color = Color3.fromRGB(255, 255, 255),
		StrokeColor = Color3.fromRGB(20, 20, 24),
		StrokeThickness = 1.5,
	}),
}

return table.freeze(DirtBoxConfig)
