--!strict
-- O que o client acrescenta a uma bandeira: o prompt de quem pode agir, o marcador sobre o
-- portador ou a bandeira caída, o contorno do inimigo que a roubou, a chamada para roubá-la e o
-- pisca antes de ela voltar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local FlagAlertConfig = require(ReplicatedStorage.Shared.FlagAlertConfig)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagRulesModule = require(ReplicatedStorage.Shared.Modules.FlagRulesModule)
local FlagServiceClient = require(script.Parent.FlagServiceClient)
local NearestPrompt = require(script.Parent.Parent.Input.NearestPrompt)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local createFlagBillboard = require(script.Parent.createFlagBillboard)
local createStealBillboard = require(script.Parent.createStealBillboard)

local PROMPT = FlagConfig.Prompt
local MARKER = FlagConfig.Marker
local STATES = FlagConfig.States

local player = Players.LocalPlayer

type State = {
	_model: Model,
	_teamName: string,
	_promptAttachment: Attachment,
	_markerAttachment: Attachment,
	_prompt: ProximityPrompt,
	_billboard: BillboardGui,
	_stealBillboard: BillboardGui,
	_carrierHighlight: Highlight,
	_connections: { RBXScriptConnection },
	_action: FlagRulesModule.Action?, -- o que o prompt oferece agora
	_isHolding: boolean,
	_isPromptShown: boolean,
}

local FlagView = {}
FlagView.__index = FlagView

export type FlagView = typeof(setmetatable({} :: State, FlagView))

local function findTeamColor(teamName: string): Color3
	for _, settings in TeamConfig.Teams do
		if settings.Name == teamName then
			return settings.HighlightColor
		end
	end

	return MARKER.PoleColor
end

-- Sem pai, para nascer desligado: quem o liga é o update
local function createPrompt(teamName: string): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT.Name
	prompt.ObjectText = (string.gsub(PROMPT.ObjectText, "{team}", teamName))
	prompt.KeyboardKeyCode = PROMPT.KeyCode
	prompt.HoldDuration = FlagConfig.HoldDuration
	prompt.MaxActivationDistance = PROMPT.MaxDistance
	prompt.Enabled = false

	return prompt
end

local function createAttachment(parent: Instance, height: number): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.yAxis * height
	attachment.Parent = parent

	return attachment
end

local function release(self: FlagView)
	if self._isHolding then
		self._isHolding = false
		FlagServiceClient.setHeld(self._teamName, false)
	end
end

local function findAction(self: FlagView, state: string): FlagRulesModule.Action?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local team = player.Team
	if not humanoid or humanoid.Health <= 0 or not team or ActionLock.isLocked() then
		return nil
	end

	return FlagRulesModule.findAction(self._teamName, state, team.Name)
end

local function updatePrompt(self: FlagView, state: string)
	local action = findAction(self, state)
	if action == self._action then
		return
	end

	self._action = action
	if not action then
		release(self)
	else
		self._prompt.ActionText = if action == "Take" then PROMPT.TakeText else PROMPT.ReturnText
	end
	NearestPrompt.set(self._prompt, action ~= nil, PROMPT.Priority)
end

local function findCarrier(model: Model): ParticipantModule.Participant?
	local carrierId = model:GetAttribute(FlagConfig.CarrierAttribute)

	return if type(carrierId) == "number" then ParticipantModule.fromId(carrierId) else nil
end

local function findCarrierHead(model: Model): BasePart?
	local carrier = findCarrier(model)
	local character = if carrier then ParticipantModule.getCharacter(carrier) else nil
	local head = if character then character:FindFirstChild("Head") else nil

	return if head and head:IsA("BasePart") then head else nil
end

local function createCarrierHighlight(): Highlight
	local settings = TeamConfig.AllyHighlight
	local highlight = Instance.new("Highlight")
	highlight.Name = "FlagCarrierHighlight"
	highlight.OutlineTransparency = FlagAlertConfig.CarrierOutlineTransparency
	highlight.FillTransparency = settings.FillTransparency
	highlight.DepthMode = settings.DepthMode
	highlight.Enabled = false
	highlight.Parent = Workspace

	return highlight
end

-- Contorno de quem roubou, só para o time dono e na cor do time dele. Como o marcador, atravessa
-- a fumaça e só some com a câmera dentro dela
local function updateCarrierHighlight(self: FlagView, state: string)
	local highlight = self._carrierHighlight
	local team = player.Team
	local carrier = if state == STATES.Carried then findCarrier(self._model) else nil
	local isThief = carrier ~= nil and team ~= nil and team.Name == self._teamName
	local character = if carrier and isThief then ParticipantModule.getCharacter(carrier) else nil
	local carrierTeam = if carrier and isThief then ParticipantModule.getTeam(carrier) else nil
	local camera = Workspace.CurrentCamera

	highlight.Adornee = character
	highlight.Enabled = character ~= nil
		and SmokeVolumeModule.findContaining(camera.CFrame.Position, 0) == nil
	if carrierTeam then
		highlight.OutlineColor = findTeamColor(carrierTeam.Name)
	end
end

-- Só serve para achar a bandeira: perto ou mirando, ela ficaria na frente do combate. Com o
-- prompt na tela, que já diz o que fazer, ficaria por cima dele
local function isStealCalledOut(self: FlagView, state: string): boolean
	local team = player.Team
	if not team or team.Name == self._teamName or self._isPromptShown then
		return false
	end
	if state == STATES.Carried or AimDownSightsState.isAiming() then
		return false
	end

	local camera = Workspace.CurrentCamera
	local offset = self._markerAttachment.WorldPosition - camera.CFrame.Position

	return offset.Magnitude >= FlagConfig.StealCallout.HideDistance
end

local function placeMarker(self: FlagView, state: string)
	local billboard = self._billboard
	if state == STATES.Carried then
		billboard.Adornee = findCarrierHead(self._model)
		billboard.StudsOffsetWorldSpace = Vector3.yAxis * MARKER.CarrierHeight
		billboard.SizeOffset = Vector2.new(0, MARKER.CarrierOffset)
	elseif state == STATES.Dropped then
		billboard.Adornee = self._markerAttachment
		billboard.StudsOffsetWorldSpace = Vector3.zero
		billboard.SizeOffset = Vector2.new(0, MARKER.DroppedOffset)
	else
		billboard.Adornee = nil
	end
end

-- Só os inimigos do time dono veem a bandeira caída piscar
local function isBlinkedOff(self: FlagView, state: string, now: number): boolean
	local team = player.Team
	local returnsAt = self._model:GetAttribute(FlagConfig.ReturnsAtAttribute)
	if state ~= STATES.Dropped or type(returnsAt) ~= "number" then
		return false
	end
	if not team or team.Name == self._teamName then
		return false
	end

	local remaining = returnsAt - now

	return remaining <= FlagConfig.Blink.Duration
		and math.floor(remaining * FlagConfig.Blink.Frequency * 2) % 2 == 0
end

local function setHidden(self: FlagView, isHidden: boolean)
	for _, part in self._model:GetChildren() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if isHidden then 1 else 0
		end
	end
end

-- Uma vez por frame; now é o relógio do server
function FlagView.update(self: FlagView, now: number)
	local state = self._model:GetAttribute(FlagConfig.StateAttribute) :: string
	local isHidden = isBlinkedOff(self, state, now)
	updatePrompt(self, state)
	placeMarker(self, state)
	updateCarrierHighlight(self, state)
	setHidden(self, isHidden)
	local isCalledOut = isStealCalledOut(self, state)
	self._stealBillboard.Enabled = isCalledOut and not isHidden
	-- A chamada substitui o ícone pequeno na bandeira caída
	self._billboard.Enabled = self._billboard.Adornee ~= nil and not isCalledOut and not isHidden
end

function FlagView.new(model: Model, root: BasePart, playerGui: Instance): FlagView
	local teamName = model:GetAttribute(FlagConfig.TeamAttribute) :: string
	local prompt = createPrompt(teamName)
	local promptAttachment = createAttachment(root, PROMPT.Height)
	prompt.Parent = promptAttachment

	local markerAttachment = createAttachment(root, MARKER.DroppedHeight)
	local color = findTeamColor(teamName)
	local stealBillboard = createStealBillboard(color, playerGui)
	stealBillboard.Adornee = markerAttachment

	local self = setmetatable({
		_model = model,
		_teamName = teamName,
		_promptAttachment = promptAttachment,
		_markerAttachment = markerAttachment,
		_prompt = prompt,
		_billboard = createFlagBillboard(color, playerGui),
		_stealBillboard = stealBillboard,
		_carrierHighlight = createCarrierHighlight(),
		_connections = {} :: { RBXScriptConnection },
		_action = nil :: FlagRulesModule.Action?,
		_isHolding = false,
		_isPromptShown = false,
	}, FlagView)

	table.insert(
		self._connections,
		prompt.PromptButtonHoldBegan:Connect(function()
			self._isHolding = true
			FlagServiceClient.setHeld(teamName, true)
		end)
	)
	table.insert(
		self._connections,
		prompt.PromptButtonHoldEnded:Connect(function()
			release(self)
		end)
	)
	table.insert(
		self._connections,
		prompt.PromptHidden:Connect(function()
			self._isPromptShown = false
			release(self)
		end)
	)
	table.insert(
		self._connections,
		prompt.PromptShown:Connect(function()
			self._isPromptShown = true
		end)
	)

	return self
end

function FlagView.Destroy(self: FlagView)
	release(self)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	NearestPrompt.remove(self._prompt)
	self._promptAttachment:Destroy()
	self._markerAttachment:Destroy()
	self._billboard:Destroy()
	self._stealBillboard:Destroy()
	self._carrierHighlight:Destroy()
end

return FlagView
