--!strict
-- Único dono do ícone do cursor: a mira o substitui no jogo, e os menus precisam dele.
-- Soltar o cursor preso em 1ª pessoa fica a cargo do botão Modal de cada menu.

local UserInputService = game:GetService("UserInputService")

local requests: { [string]: true } = {}

local Cursor = {}

-- O cursor aparece enquanto algum menu pedir
function Cursor.setVisible(owner: string, isVisible: boolean)
	requests[owner] = if isVisible then true else nil
	UserInputService.MouseIconEnabled = next(requests) ~= nil
end

return table.freeze(Cursor)
