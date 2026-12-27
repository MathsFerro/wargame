--!strict
-- O que o client desenha em uma caixa médica: a barra de vida, para os dois times, e a esfera da
-- área, só para o time do dono.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)

local BAR = MedKitConfig.HealthBar

local player = Players.LocalPlayer

type State = {
	_model: Model,
	_area: SphereHandleAdornment,
	_billboard: BillboardGui,
	_fill: Frame,
	_connection: RBXScriptConnection?,
}

local MedKitView = {}
MedKitView.__index = MedKitView

export type MedKitView = typeof(setmetatable({} :: State, MedKitView))

-- Um adorno de face dupla continua visível com a câmera dentro dele, o que uma Part esférica não
-- faz, e não entra em raios nem em colisões
local function createArea(parent: Instance): SphereHandleAdornment
	local area = Instance.new("SphereHandleAdornment")
	area.Name = "MedKitArea"
	area.Adornee = workspace.Terrain
	area.Radius = MedKitConfig.Radius
	area.Color3 = MedKitConfig.Area.Color
	area.Transparency = MedKitConfig.Area.Transparency
	area.DoubleSided = true
	area.AdornCullingMode = Enum.AdornCullingMode.Never
	area.ZIndex = 0
	area.Parent = parent

	return area
end

local function createFrame(color: Color3, transparency: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency
	frame.BorderSizePixel = 0
	frame.Parent = parent

	return frame
end

-- Sem AlwaysOnTop, paredes e blocos a escondem
local function createHealthBar(model: Model, parent: Instance): (BillboardGui, Frame)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "MedKitHealth"
	billboard.Size = BAR.Size
	billboard.MaxDistance = BAR.MaxDistance
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * BAR.Height
	billboard.Adornee = model:FindFirstChild("Body") :: BasePart?
	billboard.Parent = parent

	local background = createFrame(BAR.BackgroundColor, BAR.BackgroundTransparency, billboard)

	return billboard, createFrame(BAR.FillColor, 0, background)
end

-- Centro da base da caixa, se ela for do próprio time
function MedKitView.getAreaCenter(self: MedKitView): Vector3?
	local team = player.Team
	if not team or self._model:GetAttribute(MedKitConfig.TeamAttribute) ~= team.Name then
		return nil
	end

	return self._model:GetAttribute(MedKitConfig.PositionAttribute) :: Vector3?
end

function MedKitView.refresh(self: MedKitView)
	local center = self:getAreaCenter()
	self._area.Visible = center ~= nil
	if center then
		self._area.CFrame = CFrame.new(center)
	end

	local health = self._model:GetAttribute(MedKitConfig.HealthAttribute) :: number?
	local fraction = (health or MedKitConfig.HitsToDestroy) / MedKitConfig.HitsToDestroy
	self._fill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
end

function MedKitView.new(model: Model, parent: Instance): MedKitView
	local billboard, fill = createHealthBar(model, parent)
	local self = setmetatable({
		_model = model,
		_area = createArea(parent),
		_billboard = billboard,
		_fill = fill,
		_connection = nil :: RBXScriptConnection?,
	}, MedKitView)

	self._connection = model.AttributeChanged:Connect(function()
		self:refresh()
	end)
	self:refresh()

	return self
end

function MedKitView.Destroy(self: MedKitView)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self._area:Destroy()
	self._billboard:Destroy()
end

return MedKitView
