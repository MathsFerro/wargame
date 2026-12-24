--!strict
-- Bloco fantasma na célula de destino. Criado no client, então só o dono o vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)

local RENDER_STEP_NAME = "BlockGhost"

type State = {
	_part: Part,
}

local BlockGhost = {}
BlockGhost.__index = BlockGhost

export type BlockGhost = typeof(setmetatable({} :: State, BlockGhost))

local function createPart(): Part
	local part = Instance.new("Part")
	part.Name = "BlockGhost"
	part.Size = Vector3.one * BlockConfig.BlockSize
	part.Color = BlockPlacementConfig.Ghost.Color
	part.Transparency = BlockPlacementConfig.Ghost.Transparency
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false

	return part
end

local function setCell(self: BlockGhost, cell: Vector3?)
	if not cell then
		self._part.Parent = nil
		return
	end

	self._part.Position = BlockGridModule.toPosition(cell)
	self._part.Parent = workspace
end

function BlockGhost.new(): BlockGhost
	return setmetatable({ _part = createPart() }, BlockGhost)
end

-- findCell é chamada a cada frame; sem célula, o fantasma some
function BlockGhost.start(self: BlockGhost, findCell: () -> Vector3?)
	-- Depois da câmera e do balanço, para mirar de onde o jogador está vendo
	RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Last.Value, function()
		setCell(self, findCell())
	end)
end

function BlockGhost.stop(self: BlockGhost)
	RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
	setCell(self, nil)
end

function BlockGhost.Destroy(self: BlockGhost)
	self:stop()
	self._part:Destroy()
end

return BlockGhost
