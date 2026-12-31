--!strict
-- Esconde o chat enquanto a tela de loadout está aberta: a janela dele fica por cima das abas e
-- dos cards e bloqueia o clique. Desligar o CoreGui do chat tiraria também o botão do topo, e os
-- do jogo mudariam de lugar.

local TextChatService = game:GetService("TextChatService")

local LoadoutChat = {}

function LoadoutChat.setVisible(isVisible: boolean)
	local window = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if window then
		window.Enabled = isVisible
	end

	local inputBar = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	if inputBar then
		inputBar.Enabled = isVisible
	end
end

return table.freeze(LoadoutChat)
