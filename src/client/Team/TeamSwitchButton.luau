--!strict
-- UI provisória da troca de time, à esquerda e abaixo da barra do Roblox. Oculta por config.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamRulesModule = require(ReplicatedStorage.Shared.Modules.TeamRulesModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local LABEL = "Switch Team"
local MESSAGE_DURATION = 2
local BUTTON_SIZE = UDim2.fromOffset(140, 40)
local BUTTON_POSITION = UDim2.fromOffset(8, 66) -- abaixo dos botões do Roblox
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.5
local TEXT_COLOR = Color3.new(1, 1, 1)
local LOCKED_TEXT_TRANSPARENCY = 0.6

local localPlayer = Players.LocalPlayer

type State = {
	_screen: ScreenGui,
	_button: TextButton,
	_connections: { RBXScriptConnection },
}

local TeamSwitchButton = {}
TeamSwitchButton.__index = TeamSwitchButton

export type TeamSwitchButton = typeof(setmetatable({} :: State, TeamSwitchButton))

local function createButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Position = BUTTON_POSITION
	button.Size = BUTTON_SIZE
	button.BackgroundColor3 = BUTTON_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.FontFace = UiConfig.Font
	button.Text = LABEL
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 14
	button.TextWrapped = true
	button.Visible = TeamConfig.IsSwitchButtonVisible
	button.Parent = parent

	local corner = Instance.new("UICorner")
	corner.Parent = button

	return button
end

-- Só para exibição: quem decide a troca é o server
local function isUnlocked(): boolean
	local currentTeam = localPlayer.Team
	if not currentTeam then
		return false
	end

	for _, settings in TeamConfig.Teams do
		local team = Teams:FindFirstChild(settings.Name)
		if team and team:IsA("Team") and team ~= currentTeam then
			return TeamRulesModule.canSwitch(#currentTeam:GetPlayers(), #team:GetPlayers())
		end
	end

	return false
end

local function refresh(self: TeamSwitchButton)
	local isAvailable = isUnlocked()
	self._button.Active = isAvailable
	self._button.AutoButtonColor = isAvailable
	self._button.TextTransparency = if isAvailable then 0 else LOCKED_TEXT_TRANSPARENCY
end

local function watchTeams(self: TeamSwitchButton)
	local function update()
		refresh(self)
	end

	for _, settings in TeamConfig.Teams do
		local team = Teams:WaitForChild(settings.Name) :: Team
		table.insert(self._connections, team.PlayerAdded:Connect(update))
		table.insert(self._connections, team.PlayerRemoved:Connect(update))
	end
	table.insert(self._connections, localPlayer:GetPropertyChangedSignal("Team"):Connect(update))
	update()
end

function TeamSwitchButton.new(playerGui: Instance): TeamSwitchButton
	local screen = Instance.new("ScreenGui")
	screen.Name = "TeamSwitch"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Parent = playerGui

	local self = setmetatable({
		_screen = screen,
		_button = createButton(screen),
		_connections = {} :: { RBXScriptConnection },
	}, TeamSwitchButton)

	watchTeams(self)

	return self
end

function TeamSwitchButton.onPressed(self: TeamSwitchButton, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			if isUnlocked() then
				callback()
			end
		end)
	)
end

function TeamSwitchButton.showMessage(self: TeamSwitchButton, message: string)
	self._button.Text = message

	task.delay(MESSAGE_DURATION, function()
		if self._button.Text == message then
			self._button.Text = LABEL
		end
	end)
end

function TeamSwitchButton.Destroy(self: TeamSwitchButton)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return TeamSwitchButton
