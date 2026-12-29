--!strict
-- Ícone de terra e estoque restante sobre uma Caixa de Terra, só para o time do dono.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DirtBoxConfig = require(ReplicatedStorage.Shared.DirtBoxConfig)
local DirtBoxModule = require(ReplicatedStorage.Shared.Modules.DirtBoxModule)
local createDirtCubeIcon = require(script.Parent.Parent.DirtCounter.createDirtCubeIcon)

local ICON = DirtBoxConfig.Icon
local STOCK_TEXT = DirtBoxConfig.StockText

local player = Players.LocalPlayer

type State = {
	_model: Model,
	_billboard: BillboardGui,
	_stockLabel: TextLabel,
	_connections: { RBXScriptConnection },
}

local DirtBoxView = {}
DirtBoxView.__index = DirtBoxView

export type DirtBoxView = typeof(setmetatable({} :: State, DirtBoxView))

local function createStockLabel(parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Stock"
	label.Size = UDim2.new(1, 0, 0, STOCK_TEXT.Height)
	label.BackgroundTransparency = 1
	label.FontFace = STOCK_TEXT.Font
	label.TextColor3 = STOCK_TEXT.Color
	label.TextScaled = true
	label.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = STOCK_TEXT.StrokeColor
	stroke.Thickness = STOCK_TEXT.StrokeThickness
	stroke.Parent = label

	return label
end

-- Sem AlwaysOnTop, paredes e blocos o escondem
local function createBillboard(model: Model, parent: Instance): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "DirtBoxIcon"
	billboard.Size = UDim2.fromOffset(STOCK_TEXT.Width, STOCK_TEXT.Height + ICON.Size)
	billboard.MaxDistance = DirtBoxConfig.BillboardMaxDistance
	billboard.LightInfluence = 0
	billboard.ResetOnSpawn = false
	-- Cresce para cima do ponto: com tamanho fixo, de longe ele cobriria a caixa
	billboard.SizeOffset = Vector2.new(0, 0.5)
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * ICON.Height
	billboard.Adornee = model:FindFirstChild("Body") :: BasePart?

	local icon = createDirtCubeIcon()
	icon.AnchorPoint = Vector2.new(0.5, 1)
	icon.Position = UDim2.fromScale(0.5, 1)
	icon.Size = UDim2.fromOffset(ICON.Size, ICON.Size)
	icon.Parent = billboard
	billboard.Parent = parent

	return billboard
end

function DirtBoxView.refresh(self: DirtBoxView)
	local stock = self._model:GetAttribute(DirtBoxConfig.StockAttribute) :: number?
	self._stockLabel.Text = `{stock or DirtBoxConfig.Stock}/{DirtBoxConfig.Stock}`
	self._billboard.Enabled = DirtBoxModule.isTeamBox(player, self._model)
end

function DirtBoxView.new(model: Model, parent: Instance): DirtBoxView
	local billboard = createBillboard(model, parent)
	local self = setmetatable({
		_model = model,
		_billboard = billboard,
		_stockLabel = createStockLabel(billboard),
		_connections = {} :: { RBXScriptConnection },
	}, DirtBoxView)

	for _, attribute in { DeployableBoxConfig.TeamAttribute, DirtBoxConfig.StockAttribute } do
		local connection = model:GetAttributeChangedSignal(attribute):Connect(function()
			self:refresh()
		end)
		table.insert(self._connections, connection)
	end
	self:refresh()

	return self
end

function DirtBoxView.Destroy(self: DirtBoxView)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._billboard:Destroy()
end

return DirtBoxView
