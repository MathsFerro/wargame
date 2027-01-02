--!strict
-- API pública do ViewModel: o item que está na mão do jogador local e o que ele faz.
-- Sem item na mão (morto ou antes de nascer), os pedidos são ignorados.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModel = require(script.Parent.ViewModel)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local current: ViewModel.ViewModel? = nil
local currentToolName: string? = nil
-- Ferramentas sem estoque. Vale também para as próximas vezes que o item for sacado
local emptyTools: { [string]: boolean } = {}

local ViewModelHands = {}

function ViewModelHands.clear()
	if current then
		current:Destroy()
		current = nil
	end
end

function ViewModelHands.show(item: ViewModelConfig.Item, character: Model)
	ViewModelHands.clear()

	local viewModel = ViewModel.new(item, character)
	current = viewModel
	currentToolName = item.ToolName
	if emptyTools[item.ToolName] then
		viewModel:setItemVisible(false)
	end
end

function ViewModelHands.setEmpty(toolName: string, isEmpty: boolean)
	emptyTools[toolName] = isEmpty
	if current and currentToolName == toolName then
		current:setItemVisible(not isEmpty)
	end
end

function ViewModelHands.recoil()
	if current then
		current:recoil()
	end
end

-- Do item na mão; vale só enquanto se mira
function ViewModelHands.getAimSensitivityScale(): number
	return if current then current:getAimSensitivityScale() else 1
end

-- true com um item cuja mira é só um zoom leve, sem levar a arma ao centro da tela
function ViewModelHands.hasHipAim(): boolean
	return current ~= nil and current:hasHipAim()
end

-- true mirando com um item de zoom ajustável, quando o scroll e a pinça são do zoom
function ViewModelHands.canZoom(): boolean
	return current ~= nil and current:canZoom()
end

-- factor menor que 1 aproxima, maior que 1 afasta
function ViewModelHands.zoom(factor: number)
	if current then
		current:zoom(factor)
	end
end

-- De 0 (sem luneta) a 1 (opaca)
function ViewModelHands.getScopeOpacity(): number
	return if current then current:getScopeOpacity() else 0
end

-- nil se o item na tela não for o pedido
function ViewModelHands.getMuzzlePosition(toolName: string): Vector3?
	if not current or currentToolName ~= toolName then
		return nil
	end

	return current:getMuzzlePosition()
end

function ViewModelHands.swing()
	if current then
		current:swing()
	end
end

-- Golpe de arremesso: o item sai da mão e, se ela continuar com ele, reaparece ao fim do gesto
function ViewModelHands.throw(duration: number)
	local viewModel = current
	local toolName = currentToolName
	if not viewModel or not toolName then
		return
	end

	viewModel:swing()
	viewModel:setItemVisible(false)
	task.delay(duration, function()
		if current == viewModel and not emptyTools[toolName] then
			viewModel:setItemVisible(true)
		end
	end)
end

-- duration é o tempo da recarga que começou agora; nil encerra a recarga
function ViewModelHands.setReload(duration: number?)
	if not current then
		return
	end

	if duration then
		current:reload(duration)
		return
	end

	current:cancelReload()
end

function ViewModelHands.update(deltaTime: number, frame: ViewModel.Frame)
	if current then
		current:update(deltaTime, frame)
	end
end

return table.freeze(ViewModelHands)
