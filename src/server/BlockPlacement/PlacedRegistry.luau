--!strict
-- O que o martelo pôs no mapa, construções e obras: a pasta e a contagem do teto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)

local folder = Instance.new("Folder")
local placed: { [Instance]: true } = {}
local count = 0

local PlacedRegistry = {}

-- O atributo só replica quando muda, ou seja, ao atingir ou sair do teto
local function setCount(newCount: number)
	count = newCount
	workspace:SetAttribute(BlockPlacementConfig.LimitReachedAttribute, PlacedRegistry.isFull())
end

local function track(instance: Instance)
	placed[instance] = true
	instance.Destroying:Once(function()
		-- A obra trocada pela peça pronta já saiu da lista e passou a vaga adiante
		if placed[instance] then
			placed[instance] = nil
			setCount(count - 1)
		end
	end)
	instance.Parent = folder
end

function PlacedRegistry.init()
	folder.Name = "PlacedBlocks"
	folder.Parent = workspace
	setCount(count)
end

function PlacedRegistry.isFull(): boolean
	return count >= BlockPlacementConfig.MaxPlacedBlocks
end

function PlacedRegistry.add(instance: Instance)
	setCount(count + 1)
	track(instance)
end

-- A vaga passa de uma para a outra sem a contagem mudar: perto do teto, o fantasma dos outros
-- jogadores piscaria em vermelho
function PlacedRegistry.replace(old: Instance, new: Instance)
	placed[old] = nil
	track(new)
	old:Destroy()
end

-- A contagem desce pelo Destroying de cada um
function PlacedRegistry.removeAll()
	for _, instance in folder:GetChildren() do
		instance:Destroy()
	end
end

return table.freeze(PlacedRegistry)
