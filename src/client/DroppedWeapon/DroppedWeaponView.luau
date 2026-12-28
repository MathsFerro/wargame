--!strict
-- O que o client desenha para uma arma no chão: o modelo, o pisca do fim e o prompt de pegar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local DroppedWeaponFall = require(script.Parent.DroppedWeaponFall)
local DroppedWeaponModels = require(script.Parent.DroppedWeaponModels)
local DroppedWeaponPromptGui = require(script.Parent.DroppedWeaponPromptGui)
local NearestPrompt = require(script.Parent.Parent.Input.NearestPrompt)

local PROMPT = DroppedWeaponConfig.Prompt
local BLINK = DroppedWeaponConfig.Blink

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

type State = {
	_part: BasePart,
	_weaponId: string,
	_model: Model,
	_attachment: Attachment,
	_prompt: ProximityPrompt,
	_connections: { RBXScriptConnection },
}

local DroppedWeaponView = {}
DroppedWeaponView.__index = DroppedWeaponView

export type DroppedWeaponView = typeof(setmetatable({} :: State, DroppedWeaponView))

-- Nasce desligado: quem o liga é o setUsable
local function createPrompt(): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT.Name
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.KeyboardKeyCode = PROMPT.KeyCode
	prompt.HoldDuration = PROMPT.HoldDuration
	prompt.MaxActivationDistance = PROMPT.MaxDistance
	-- O boneco que renasce em cima da arma tamparia o prompt. Quem confere a visão é o server
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false

	return prompt
end

local function hideGui(self: DroppedWeaponView)
	DroppedWeaponPromptGui.hide(self._prompt, self._weaponId)
end

local function connectPrompt(self: DroppedWeaponView, onTriggered: (part: BasePart) -> ())
	local prompt = self._prompt
	table.insert(
		self._connections,
		prompt.PromptShown:Connect(function(inputType)
			local showsKey = inputType == Enum.ProximityPromptInputType.Keyboard
			DroppedWeaponPromptGui.show(prompt, self._weaponId, showsKey, playerGui)
		end)
	)
	table.insert(
		self._connections,
		prompt.PromptHidden:Connect(function()
			hideGui(self)
		end)
	)
	table.insert(
		self._connections,
		prompt.Triggered:Connect(function()
			onTriggered(self._part)
		end)
	)
end

function DroppedWeaponView.new(
	part: BasePart,
	weaponId: string,
	onTriggered: (part: BasePart) -> ()
): DroppedWeaponView
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.yAxis * PROMPT.Height
	local prompt = createPrompt()
	prompt.Parent = attachment
	attachment.Parent = part

	local self = setmetatable({
		_part = part,
		_weaponId = weaponId,
		_model = DroppedWeaponModels.acquire(weaponId),
		_attachment = attachment,
		_prompt = prompt,
		_connections = {} :: { RBXScriptConnection },
	}, DroppedWeaponView)
	connectPrompt(self, onTriggered)
	self:place()

	return self
end

-- Anima a queda se ela é recente; uma arma parada há tempo já aparece deitada
function DroppedWeaponView.place(self: DroppedWeaponView)
	local part = self._part
	local startedAt = part:GetAttribute(DroppedWeaponConfig.FallStartedAtAttribute)
	local fromHeight = part:GetAttribute(DroppedWeaponConfig.FallHeightAttribute)
	local isFresh = type(startedAt) == "number"
		and workspace:GetServerTimeNow() - startedAt < DroppedWeaponConfig.Fall.MaxAge
	if isFresh and type(fromHeight) == "number" then
		local height = math.max(fromHeight - part.Position.Y, 0)
		DroppedWeaponFall.start(self._model, part.CFrame, height)
		return
	end

	DroppedWeaponFall.stop(self._model)
	DroppedWeaponModels.pose(self._model, part.CFrame, 0, 1)
end

function DroppedWeaponView.setUsable(self: DroppedWeaponView, isUsable: boolean)
	NearestPrompt.set(self._prompt, isUsable)
end

-- now no relógio do server
function DroppedWeaponView.blink(self: DroppedWeaponView, now: number)
	local expiresAt = self._part:GetAttribute(DroppedWeaponConfig.ExpiresAtAttribute)
	if type(expiresAt) ~= "number" or expiresAt - now > BLINK.Duration then
		return
	end

	local elapsed = BLINK.Duration - (expiresAt - now)
	local wave = (1 - math.cos(elapsed * BLINK.Frequency * math.pi * 2)) / 2
	DroppedWeaponModels.setTransparency(self._model, BLINK.MaxTransparency * wave)
end

function DroppedWeaponView.Destroy(self: DroppedWeaponView)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	hideGui(self)
	NearestPrompt.remove(self._prompt)
	self._attachment:Destroy()
	DroppedWeaponFall.stop(self._model)
	DroppedWeaponModels.release(self._weaponId, self._model)
end

return DroppedWeaponView
