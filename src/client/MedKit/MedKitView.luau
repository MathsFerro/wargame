--!strict
-- A esfera da área de uma caixa médica, só para o time do dono.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)

local player = Players.LocalPlayer

type State = {
	_model: Model,
	_area: SphereHandleAdornment,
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

-- Centro da base da caixa, se ela for do próprio time
function MedKitView.getAreaCenter(self: MedKitView): Vector3?
	local team = player.Team
	if not team or self._model:GetAttribute(DeployableBoxConfig.TeamAttribute) ~= team.Name then
		return nil
	end

	return self._model:GetAttribute(DeployableBoxConfig.PositionAttribute) :: Vector3?
end

function MedKitView.refresh(self: MedKitView)
	local center = self:getAreaCenter()
	self._area.Visible = center ~= nil
	if center then
		self._area.CFrame = CFrame.new(center)
	end
end

function MedKitView.new(model: Model, parent: Instance): MedKitView
	local self = setmetatable({
		_model = model,
		_area = createArea(parent),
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
end

return MedKitView
