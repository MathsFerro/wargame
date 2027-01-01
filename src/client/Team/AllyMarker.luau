--!strict
-- Losango na cor do time sobre um aliado: tamanho fixo na tela, visível através das paredes e
-- só enquanto o aliado está vivo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

type State = {
	_billboard: BillboardGui,
	-- Espera as peças do corpo e, depois delas, a morte
	_connection: RBXScriptConnection?,
}

-- Medidas do losango. Sem elas, valem as dos aliados
export type Style = typeof(TeamConfig.AllyMarker)

local AllyMarker = {}
AllyMarker.__index = AllyMarker

export type AllyMarker = typeof(setmetatable({} :: State, AllyMarker))

local function createDiamond(parent: Instance, color: Color3, config: Style)
	local diamond = Instance.new("Frame")
	diamond.AnchorPoint = Vector2.one / 2
	diamond.Position = UDim2.fromScale(0.5, 0.5)
	diamond.Size = UDim2.fromOffset(config.Side, config.Side)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = color
	diamond.BorderSizePixel = 0
	diamond.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = config.StrokeColor
	stroke.Thickness = config.StrokeThickness
	stroke.Parent = diamond
end

local function createBillboard(color: Color3, parent: Instance, config: Style): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "AllyMarker"
	-- Só Offset: o ícone não cresce nem encolhe com a distância
	billboard.Size = UDim2.fromOffset(config.BoxSize, config.BoxSize)
	-- Cresce para cima do ponto, para não cobrir a cabeça de longe
	billboard.SizeOffset = Vector2.new(0, 0.5)
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * config.Height
	billboard.MaxDistance = config.MaxDistance
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	createDiamond(billboard, color, config)
	billboard.Parent = parent

	return billboard
end

local function disconnect(self: AllyMarker)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

-- Retorna se o corpo já tinha as peças de que o losango precisa
local function attach(self: AllyMarker, character: Model): boolean
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid?
	if not head or not humanoid then
		return false
	end

	disconnect(self)
	if humanoid.Health <= 0 then
		return true
	end

	self._billboard.Adornee = head :: BasePart
	-- O corpo de quem morre só fica invisível, então o ícone precisa sair por conta própria
	self._connection = humanoid.Died:Connect(function()
		self._billboard.Adornee = nil
	end)

	return true
end

-- Por evento, e não WaitForChild: em um corpo que some antes de carregar, a thread ficaria presa
local function attachWhenLoaded(self: AllyMarker, character: Model)
	if attach(self, character) then
		return
	end

	self._connection = character.ChildAdded:Connect(function()
		attach(self, character)
	end)
end

function AllyMarker.new(
	character: Model,
	color: Color3,
	parent: Instance,
	style: Style?
): AllyMarker
	local self = setmetatable({
		_billboard = createBillboard(color, parent, style or TeamConfig.AllyMarker),
		_connection = nil :: RBXScriptConnection?,
	}, AllyMarker)

	attachWhenLoaded(self, character)

	return self
end

function AllyMarker.Destroy(self: AllyMarker)
	disconnect(self)
	self._billboard:Destroy()
end

return AllyMarker
