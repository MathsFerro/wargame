--!strict
-- Botão "Deploy", com a contagem do respawn, o estado de envio e a mensagem de recusa. Com o
-- jogador vivo vira "Confirm".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local NotificationConfig = require(ReplicatedStorage.Shared.NotificationConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local TEXT = "DEPLOY"
local DEPLOYING_TEXT = "DEPLOYING..."
local CONFIRM_TEXT = "CONFIRM"
local TEXT_SIZE = 28
local MESSAGE_SIZE = 14

type State = {
	_button: TextButton,
	_messageLabel: TextLabel,
	_connections: { RBXScriptConnection },
}

local LoadoutDeployButton = {}
LoadoutDeployButton.__index = LoadoutDeployButton

export type LoadoutDeployButton = typeof(setmetatable({} :: State, LoadoutDeployButton))

local function setEnabled(button: TextButton, isEnabled: boolean)
	button.Active = isEnabled
	button.AutoButtonColor = isEnabled
	button.BackgroundColor3 = if isEnabled then ui.DeployColor else ui.DisabledButtonColor
end

-- Centralizado no rodapé, com a mensagem ao lado para não tirar altura da janela
function LoadoutDeployButton.new(parent: Instance): LoadoutDeployButton
	local button = LoadoutElements.createCardButton("Deploy", parent)
	button.AnchorPoint = Vector2.one / 2
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromOffset(config.DeployWidth, config.DeployHeight)
	button.BackgroundTransparency = 0
	button.FontFace = menu.TitleFont
	button.TextColor3 = menu.TextColor
	button.TextSize = TEXT_SIZE

	local messageLabel = SettingsElements.createLabel("", MESSAGE_SIZE, parent)
	messageLabel.TextWrapped = true
	local messageLeft = config.DeployWidth / 2 + config.Padding
	messageLabel.Position = UDim2.new(0.5, messageLeft, 0, 0)
	messageLabel.Size = UDim2.new(0.5, -(messageLeft + config.Padding), 1, 0)

	return setmetatable({
		_button = button,
		_messageLabel = messageLabel,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutDeployButton)
end

-- Enquanto faltar tempo, o botão fica desativado e mostra a contagem
function LoadoutDeployButton.setCountdown(self: LoadoutDeployButton, remainingSeconds: number)
	local isReady = remainingSeconds <= 0

	setEnabled(self._button, isReady)
	self._button.Text = if isReady then TEXT else `{TEXT} ({math.ceil(remainingSeconds)})`
end

-- Pedido em andamento: desativado até o personagem nascer ou a contagem voltar
function LoadoutDeployButton.setDeploying(self: LoadoutDeployButton)
	self._messageLabel.Text = ""
	setEnabled(self._button, false)
	self._button.Text = DEPLOYING_TEXT
end

-- A recusa de um pedido; vazia, limpa a anterior
function LoadoutDeployButton.setMessage(self: LoadoutDeployButton, message: string)
	self._messageLabel.Text = message
	if message ~= "" then
		StudioSounds.playPersonal(NotificationConfig.ErrorSoundName)
	end
end

function LoadoutDeployButton.setNextRespawn(self: LoadoutDeployButton)
	self._messageLabel.Text = ""
	setEnabled(self._button, true)
	self._button.Text = CONFIRM_TEXT
end

function LoadoutDeployButton.onPressed(self: LoadoutDeployButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			if self._button.Active then
				callback()
			end
		end)
	)
end

function LoadoutDeployButton.Destroy(self: LoadoutDeployButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

return LoadoutDeployButton
