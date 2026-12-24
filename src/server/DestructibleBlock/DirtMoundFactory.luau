--!strict
-- Monta o monte de blocos de terra a partir da config.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)

local DirtMoundFactory = {}

local function createBlock(position: Vector3): Part
	local block = Instance.new("Part")
	block.Name = "DirtBlock"
	block.Anchored = true
	block.Size = Vector3.one * BlockConfig.BlockSize
	block.Position = position
	block.Color = BlockConfig.Mound.Color
	block.Material = BlockConfig.Mound.Material
	block:AddTag(BlockConfig.Tag)

	return block
end

function DirtMoundFactory.create()
	local settings = BlockConfig.Mound
	local count = settings.BlockCount
	-- Centro do primeiro bloco: canto de baixo do monte
	local firstPosition = settings.BaseCenter
		+ Vector3.new(1 - count.X, 1, 1 - count.Z) * (BlockConfig.BlockSize / 2)

	local mound = Instance.new("Folder")
	mound.Name = "DirtMound"

	for x = 0, count.X - 1 do
		for y = 0, count.Y - 1 do
			for z = 0, count.Z - 1 do
				local offset = Vector3.new(x, y, z) * BlockConfig.BlockSize
				createBlock(firstPosition + offset).Parent = mound
			end
		end
	end

	mound.Parent = workspace
end

return table.freeze(DirtMoundFactory)
