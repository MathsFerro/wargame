--!strict
-- Botão que liga e desliga a corrida no toque.

local ToggleButton = require(script.Parent.Parent.Input.ToggleButton)

local SprintButton = {}

function SprintButton.new(playerGui: Instance): ToggleButton.ToggleButton
	return ToggleButton.new(playerGui, {
		text = "Sprint",
		screenName = "SprintControls",
		-- Logo acima do botão Aim
		position = UDim2.new(1, -206, 1, -144),
	})
end

return SprintButton
