--!strict
-- Som de clique dos menus: toca a cada botão ativado das telas observadas, só para quem clicou.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StudioSounds = require(script.Parent.StudioSounds)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

-- Os botões já vistos, com ou sem som: um que sai da tela e volta não ganha outra conexão
local knownButtons: { [GuiButton]: true } = {}

local function play()
	StudioSounds.playPersonal(UiConfig.ClickSoundName)
end

local function remember(button: GuiButton)
	knownButtons[button] = true
	button.Destroying:Once(function()
		knownButtons[button] = nil
	end)
end

-- Botão desativado (Active desligado) não dispara o Activated, então não toca. A conexão acaba
-- com o botão
local function watchButton(instance: Instance)
	if not instance:IsA("GuiButton") or knownButtons[instance] then
		return
	end

	remember(instance)
	instance.Activated:Connect(play)
end

local MenuClickSound = {}

-- Vale para os botões que a tela já tem e para os que entrarem depois. silentButtons são os que
-- só engolem toques, como o fundo de uma janela
function MenuClickSound.watch(screen: ScreenGui, silentButtons: { GuiButton }?)
	for _, button in silentButtons or {} do
		remember(button)
	end

	screen.DescendantAdded:Connect(watchButton)
	for _, descendant in screen:GetDescendants() do
		watchButton(descendant)
	end
end

return table.freeze(MenuClickSound)
