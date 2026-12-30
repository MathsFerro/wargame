--!strict
-- Uniforme de soldado e o que sai do avatar para ele aparecer. As imagens ficam em
-- assets/images/uniform/, em duas variantes (cáqui e cinza); trocar de variante é trocar os três
-- primeiros valores. ID vazio mantém a roupa do avatar.

local UniformConfig = {
	-- O ID é o da imagem, não o do Decal que o envio de um PNG cria junto
	ShirtTemplateId = "rbxassetid://124400956439877", -- shirt_khaki.png
	PantsTemplateId = "rbxassetid://97570032936290", -- pants_khaki.png
	SleeveColor = Color3.fromRGB(156, 140, 100), -- manga em 1ª pessoa; a cor base da imagem
	-- Do avatar só ficam os itens de rosto, onde entram os óculos
	KeptAccessoryTypes = table.freeze({
		[Enum.AccessoryType.Face] = true,
		[Enum.AccessoryType.Eyebrow] = true,
		[Enum.AccessoryType.Eyelash] = true,
	}),
	-- Para os acessórios antigos, sem tipo
	KeptAttachmentNames = table.freeze({ "FaceFrontAttachment", "FaceCenterAttachment" }),
}

return table.freeze(UniformConfig)
