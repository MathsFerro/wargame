--!strict
-- API pública do ViewModel: o item que está na mão do jogador local e o que ele faz.
-- Sem item na mão (morto ou antes de nascer), os pedidos são ignorados.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MovementTracker = require(script.Parent.Parent.Camera.MovementTracker)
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

function ViewModelHands.swing()
	if current then
		current:swing()
	end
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

function ViewModelHands.update(
	deltaTime: number,
	motion: MovementTracker.Motion,
	isVisible: boolean,
	isAiming: boolean
)
	if current then
		current:update(deltaTime, motion, isVisible, isAiming)
	end
end

return table.freeze(ViewModelHands)
