--!strict
-- Uniforme de soldado e o que sai do avatar para ele aparecer. As imagens ficam em
-- assets/images/uniform/, em duas variantes (cáqui e cinza); trocar de variante é trocar os três
-- primeiros valores. ID vazio mantém a roupa do avatar.

local VipConfig = require(script.Parent.VipConfig)

local UniformConfig = {
	-- O ID é o da imagem, não o do Decal que o envio de um PNG cria junto
	ShirtTemplateId = "rbxassetid://124400956439877", -- shirt_khaki.png
	PantsTemplateId = "rbxassetid://97570032936290", -- pants_khaki.png
	SleeveColor = Color3.fromRGB(156, 140, 100), -- manga em 1ª pessoa; a cor base da imagem
	-- Uniforme do VIP (shirt_vip.png e pants_vip.png). ID vazio: o VIP usa o comum
	VipShirtTemplateId = "rbxassetid://103883087457023", -- shirt_vip.png
	VipPantsTemplateId = "rbxassetid://127912168273396", -- pants_vip.png
	VipSleeveColor = Color3.fromRGB(46, 48, 54), -- a cor base da imagem VIP
	VipCuffColor = VipConfig.GoldColor, -- punho da manga em 1ª pessoa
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
