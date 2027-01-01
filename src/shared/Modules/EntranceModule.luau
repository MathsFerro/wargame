--!strict
-- Entrada dos blocos de uma tela: surgem um depois do outro, crescendo. Cada bloco diz como se
-- desenha; o módulo só dá o andamento. Valores em UiConfig.Entrance.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = ui.Entrance

-- progress vai de 0 (fora do lugar) a 1; antes da vez dele, isShown é false
export type Apply = (progress: number, isShown: boolean) -> ()

local EntranceModule = {}

function EntranceModule.getScale(progress: number): number
	return config.Scale + (1 - config.Scale) * progress
end

-- Começa a entrada, na ordem da lista. Devolve a função que a encerra, com tudo no lugar
function EntranceModule.play(appliers: { Apply }): () -> ()
	local springs: { SpringModule.Spring<number> } = {}
	local threads: { thread } = {}

	for index, apply in appliers do
		local spring = SpringModule.new(0, config.Spring)
		springs[index] = spring
		apply(0, false)
		threads[index] = task.delay((index - 1) * config.Interval, function()
			spring:Bind(function(progress)
				apply(progress, true)
			end)
			apply(0, true)
			spring:SetTarget(1)
		end)
	end

	return function()
		for _, thread in threads do
			task.cancel(thread)
		end
		for _, spring in springs do
			spring:Destroy()
		end
		for _, apply in appliers do
			apply(1, true)
		end
		table.clear(threads)
		table.clear(springs)
		table.clear(appliers)
	end
end

-- Para peças sem animação própria: escala cada uma e a esconde até a vez dela. Não mexe no Visible,
-- que é de quem é dono da peça
function EntranceModule.playObjects(objects: { GuiObject }): () -> ()
	local appliers: { Apply } = {}
	for index, object in objects do
		local scale = object:FindFirstChild("EntranceScale") :: UIScale?
		if not scale then
			local created = Instance.new("UIScale")
			created.Name = "EntranceScale"
			created.Parent = object
			scale = created
		end

		local uiScale = scale :: UIScale
		appliers[index] = function(progress, isShown)
			uiScale.Scale = if isShown then EntranceModule.getScale(progress) else 0
		end
	end

	return EntranceModule.play(appliers)
end

return table.freeze(EntranceModule)
