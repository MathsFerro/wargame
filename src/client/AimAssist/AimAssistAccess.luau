--!strict
-- Quando as ajudas de mira podem agir: só no toque, com o ajuste ligado, nenhum menu aberto e
-- fora de escada.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsState = require(script.Parent.Parent.Settings.SettingsState)

local isWindowFocused = true

local AimAssistAccess = {}

function AimAssistAccess.canUse(settingName: string): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
		and SettingsState.get(settingName) == SettingsConfig.Toggle.On
		and isWindowFocused
		and not GuiService.MenuIsOpen
		and not ActionLock.isLocked()
		and not LadderState.isClimbing()
end

UserInputService.WindowFocusReleased:Connect(function()
	isWindowFocused = false
end)
UserInputService.WindowFocused:Connect(function()
	isWindowFocused = true
end)
-- O celular pode não avisar que a janela voltou a ter foco, e um toque novo só chega com ela em foco.
-- Vale também o toque em botões, que o jogo já processou
UserInputService.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.Touch then
		isWindowFocused = true
	end
end)

return table.freeze(AimAssistAccess)
