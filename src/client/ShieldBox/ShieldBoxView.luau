--!strict
-- O que o client acrescenta a uma Caixa de Shields: o prompt e o ícone, só para o time do dono.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local NearestPrompt = require(script.Parent.Parent.Input.NearestPrompt)
local ShieldBoxConfig = require(ReplicatedStorage.Shared.ShieldBoxConfig)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)
local createScaledShieldIcon = require(script.Parent.createScaledShieldIcon)

local PROMPT = ShieldBoxConfig.Prompt
local ICON = ShieldBoxConfig.Icon

local player = Players.LocalPlayer

type State = {
	_model: Model,
	_attachment: Attachment,
	_prompt: ProximityPrompt,
	_billboard: BillboardGui,
	_connections: { RBXScriptConnection },
	_hasUsedPress: boolean, -- o aperto atual já valeu um uso
}

local ShieldBoxView = {}
ShieldBoxView.__index = ShieldBoxView

export type ShieldBoxView = typeof(setmetatable({} :: State, ShieldBoxView))

-- Sem pai, para nascer desligado: quem o liga é o refresh
local function createPrompt(): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT.Name
	prompt.ActionText = PROMPT.ActionText
	prompt.KeyboardKeyCode = PROMPT.KeyCode
	prompt.HoldDuration = PROMPT.HoldDuration
	prompt.MaxActivationDistance = PROMPT.MaxDistance
	prompt.UIOffset = PROMPT.UIOffset
	prompt.Enabled = false

	return prompt
end

-- Sem AlwaysOnTop, paredes e blocos o escondem
local function createBillboard(body: BasePart?, parent: Instance): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "ShieldBoxIcon"
	billboard.MaxDistance = ICON.MaxDistance
	billboard.LightInfluence = 0
	-- Cresce para cima do ponto: com tamanho fixo, de longe ele cobriria a caixa
	billboard.SizeOffset = Vector2.new(0, 0.5)
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * ICON.Height
	billboard.Adornee = body
	local icon = createScaledShieldIcon(billboard, ICON.Scale)
	billboard.Size = UDim2.fromOffset(icon.Size.X, icon.Size.Y)
	billboard.Parent = parent

	return billboard
end

local function isAlive(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	return humanoid ~= nil and humanoid.Health > 0
end

function ShieldBoxView.refresh(self: ShieldBoxView)
	local team = player.Team
	local isAllied = team ~= nil
		and self._model:GetAttribute(DeployableBoxConfig.TeamAttribute) == team.Name
	local character = player.Character
	local canUse = isAllied
		and isAlive()
		and not ActionLock.isLocked()
		and character ~= nil
		and not ShieldModule.isFull(character)

	local stock = self._model:GetAttribute(ShieldBoxConfig.StockAttribute)
	self._prompt.ObjectText = (string.gsub(PROMPT.ObjectText, "{stock}", tostring(stock or 0)))
	NearestPrompt.set(self._prompt, canUse)
	self._billboard.Enabled = isAllied
end

-- onTriggered recebe a caixa do prompt usado
function ShieldBoxView.new(
	model: Model,
	parent: Instance,
	onTriggered: (model: Model) -> ()
): ShieldBoxView
	local body = model:FindFirstChild("Body") :: BasePart?
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.yAxis * PROMPT.Height
	local prompt = createPrompt()
	prompt.Parent = attachment
	attachment.Parent = body

	local self = setmetatable({
		_model = model,
		_attachment = attachment,
		_prompt = prompt,
		_billboard = createBillboard(body, parent),
		_connections = {} :: { RBXScriptConnection },
		_hasUsedPress = false,
	}, ShieldBoxView)

	table.insert(
		self._connections,
		model.AttributeChanged:Connect(function()
			self:refresh()
		end)
	)
	table.insert(
		self._connections,
		prompt.PromptButtonHoldBegan:Connect(function()
			self._hasUsedPress = false
		end)
	)
	-- Um aperto vale um uso, mesmo que o prompt dispare de novo
	table.insert(
		self._connections,
		prompt.Triggered:Connect(function()
			if self._hasUsedPress then
				return
			end

			self._hasUsedPress = true
			onTriggered(model)
		end)
	)
	self:refresh()

	return self
end

function ShieldBoxView.Destroy(self: ShieldBoxView)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	NearestPrompt.remove(self._prompt)
	self._attachment:Destroy()
	self._billboard:Destroy()
end

return ShieldBoxView
