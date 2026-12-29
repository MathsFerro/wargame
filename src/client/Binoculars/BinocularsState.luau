--!strict
-- Se o jogador local está olhando pelo binóculo, para a câmera e o item na tela.

local isZoomed = false

local BinocularsState = {}

function BinocularsState.isZoomed(): boolean
	return isZoomed
end

-- Só o controlador do binóculo chama
function BinocularsState.setZoomed(value: boolean)
	isZoomed = value
end

return table.freeze(BinocularsState)
