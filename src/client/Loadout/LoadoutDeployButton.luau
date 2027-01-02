--!strict
-- Botão "Deploy", com a contagem do respawn, o estado de envio e, ao lado, a mensagem de recusa ou,
-- sem ela, a nota da aba aberta. Com o jogador vivo vira "Confirm".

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
local NOTE_SIZE = 11

type State = {
	_button: TextButton,
	_messageLabel: TextLabel,
	_noteLabel: TextLabel,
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

-- À direita do botão, na altura do rodapé
local function createSideLabel(textSize: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel("", textSize, parent)
	label.TextWrapped = true
	local left = config.DeployWidth / 2 + config.Padding
	label.Position = UDim2.new(0.5, left, 0, 0)
	label.Size = UDim2.new(0.5, -(left + config.Padding), 1, 0)

	return label
end

-- A mensagem de recusa tem a vez: a nota só aparece sem ela
local function setMessageText(self: LoadoutDeployButton, message: string)
	self._messageLabel.Text = message
	self._noteLabel.Visible = message == ""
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

	local noteLabel = createSideLabel(NOTE_SIZE, parent)
	noteLabel.TextColor3 = ui.MutedTextColor

	return setmetatable({
		_button = button,
		_messageLabel = createSideLabel(MESSAGE_SIZE, parent),
		_noteLabel = noteLabel,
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
	setMessageText(self, "")
	setEnabled(self._button, false)
	self._button.Text = DEPLOYING_TEXT
end

-- A recusa de um pedido; vazia, limpa a anterior
function LoadoutDeployButton.setMessage(self: LoadoutDeployButton, message: string)
	setMessageText(self, message)
	if message ~= "" then
		StudioSounds.playPersonal(NotificationConfig.ErrorSoundName)
	end
end

-- Aviso discreto da aba aberta, como o do ranking; vazio, some
function LoadoutDeployButton.setNote(self: LoadoutDeployButton, note: string)
	self._noteLabel.Text = note
end

function LoadoutDeployButton.setNextRespawn(self: LoadoutDeployButton)
	setMessageText(self, "")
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
