--!strict
-- Fantasma da construção escolhida, onde ela vai ficar. Criado no client, então só o dono o vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModelModule = require(ReplicatedStorage.Shared.Modules.ConstructionModelModule)

local RENDER_STEP_NAME = "BlockGhost"

export type Placement = {
	construction: ConstructionConfig.Construction,
	cframe: CFrame, -- centro do volume, virado para a direção de construção
	isValid: boolean, -- se daria para construir agora; senão, fica vermelho
}

-- offset corrige o giro próprio de cada modelo em relação ao volume
type Model = { part: BasePart, offset: CFrame }

type State = {
	_models: { [string]: Model },
	_shown: BasePart?,
	-- O que o fantasma mostrado tem agora
	_cframe: CFrame?,
	_isValid: boolean?,
}

local BlockGhost = {}
BlockGhost.__index = BlockGhost

export type BlockGhost = typeof(setmetatable({} :: State, BlockGhost))

local function paint(part: BasePart, isValid: boolean)
	local ghost = BlockPlacementConfig.Ghost
	local color = if isValid then ghost.Color else ghost.InvalidColor
	part.Color = color
	for _, child in part:GetChildren() do
		if child:IsA("BasePart") then
			child.Color = color
		end
	end
end

local function makeGhostly(part: BasePart)
	-- O volume invisível do arame continua invisível: só os anéis aparecem
	if part.Transparency < 1 then
		part.Transparency = BlockPlacementConfig.Ghost.Transparency
	end
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
end

local function createModel(construction: ConstructionConfig.Construction): Model
	local part = ConstructionModelModule.build(construction, CFrame.identity)
	part.Name = "BlockGhost"
	makeGhostly(part)
	for _, child in part:GetChildren() do
		if child:IsA("BasePart") then
			makeGhostly(child)
		end
	end

	return { part = part, offset = part.CFrame }
end

local function setPlacement(self: BlockGhost, placement: Placement?)
	local model: Model? = nil
	if placement then
		local id = placement.construction.Id
		model = self._models[id] or createModel(placement.construction)
		self._models[id] = model :: Model
	end

	local part = if model then model.part else nil
	local isNewModel = self._shown ~= part
	if self._shown and isNewModel then
		self._shown.Parent = nil
	end
	self._shown = part
	if not placement or not model then
		return
	end

	-- Roda a cada frame: sem mudança, não há o que repintar nem mover
	local isUnchanged = not isNewModel
		and placement.cframe == self._cframe
		and placement.isValid == self._isValid
	if isUnchanged then
		return
	end

	self._cframe = placement.cframe
	self._isValid = placement.isValid
	paint(model.part, placement.isValid)
	model.part:PivotTo(placement.cframe * model.offset)
	model.part.Parent = workspace
end

function BlockGhost.new(): BlockGhost
	return setmetatable({ _models = {}, _shown = nil :: BasePart? }, BlockGhost)
end

-- find é chamada a cada frame; sem resultado, o fantasma some
function BlockGhost.start(self: BlockGhost, find: () -> Placement?)
	-- Depois da câmera e do balanço, para mirar de onde o jogador está vendo
	RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Last.Value, function()
		setPlacement(self, find())
	end)
end

function BlockGhost.stop(self: BlockGhost)
	RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
	setPlacement(self, nil)
end

function BlockGhost.Destroy(self: BlockGhost)
	self:stop()
	for _, model in self._models do
		model.part:Destroy()
	end
	table.clear(self._models)
end

return BlockGhost
