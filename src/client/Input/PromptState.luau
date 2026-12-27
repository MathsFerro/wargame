--!strict
-- Quais teclas um ProximityPrompt visível está usando, para quem divide a mesma tecla ceder a vez.

local ProximityPromptService = game:GetService("ProximityPromptService")

local shownPrompts: { [ProximityPrompt]: true } = {}

ProximityPromptService.PromptShown:Connect(function(prompt)
	shownPrompts[prompt] = true
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	shownPrompts[prompt] = nil
end)

local PromptState = {}

function PromptState.isKeyTaken(keyCode: Enum.KeyCode): boolean
	for prompt in shownPrompts do
		-- Um prompt destruído pode sumir sem avisar
		if not prompt:IsDescendantOf(game) then
			shownPrompts[prompt] = nil
		elseif prompt.Enabled and prompt.KeyboardKeyCode == keyCode then
			return true
		end
	end

	return false
end

return table.freeze(PromptState)
