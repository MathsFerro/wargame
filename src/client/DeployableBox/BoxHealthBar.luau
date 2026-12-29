--!strict
-- Barra de vida sobre uma caixa, para os dois times. Sem AlwaysOnTop, paredes e blocos a escondem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DirtBoxConfig = require(ReplicatedStorage.Shared.DirtBoxConfig)

local BAR = DeployableBoxConfig.HealthBar

type State = {
	_model: Model,
	_billboard: BillboardGui,
	_fill: Frame,
	_connection: RBXScriptConnection?,
}

local BoxHealthBar = {}
BoxHealthBar.__index = BoxHealthBar

export type BoxHealthBar = typeof(setmetatable({} :: State, BoxHealthBar))

local function createFrame(color: Color3, transparency: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

local function createBillboard(model: Model, parent: Instance): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "BoxHealth"
	billboard.Size = BAR.Size
	-- A Caixa de Terra some mais perto que as outras
	billboard.MaxDistance = if model:HasTag(DirtBoxConfig.Tag)
		then DirtBoxConfig.BillboardMaxDistance
		else BAR.MaxDistance
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * BAR.Height
	billboard.Adornee = model:FindFirstChild("Body") :: BasePart?
	billboard.Parent = parent

	return billboard
end

function BoxHealthBar.refresh(self: BoxHealthBar)
	local maximum = DeployableBoxConfig.HitsToDestroy
	local health = self._model:GetAttribute(DeployableBoxConfig.HealthAttribute) :: number?
	self._fill.Size = UDim2.fromScale(math.clamp((health or maximum) / maximum, 0, 1), 1)
end

function BoxHealthBar.new(model: Model, parent: Instance): BoxHealthBar
	local billboard = createBillboard(model, parent)
	local background = createFrame(BAR.BackgroundColor, BAR.BackgroundTransparency, billboard)
	local self = setmetatable({
		_model = model,
		_billboard = billboard,
		_fill = createFrame(BAR.FillColor, 0, background),
		_connection = nil :: RBXScriptConnection?,
	}, BoxHealthBar)

	self._connection = model
		:GetAttributeChangedSignal(DeployableBoxConfig.HealthAttribute)
		:Connect(function()
			self:refresh()
		end)
	self:refresh()

	return self
end

function BoxHealthBar.Destroy(self: BoxHealthBar)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self._billboard:Destroy()
end

return BoxHealthBar
