--!strict
-- Peças sólidas e invisíveis que só o cálculo de caminho vê, para corrigir o que ele entende errado de
-- uma construção. Cada uma some junto com a dona.

local PhysicsService = game:GetService("PhysicsService")

local GROUP = "BotPathShape"

-- Fora da construção: como filhas dela, contariam como peças dela
local folder = Instance.new("Folder")
folder.Name = "BotPathShapes"
local owners: { [Instance]: true } = {}

local BotPathShapes = {}

-- O cálculo só considera o que colide, e com CanCollide ligado o CanQuery não tem efeito. É o grupo, sem
-- colidir com nenhum outro, que deixa as peças fora da física, dos raios e das outras consultas
local function isolateGroup()
	for _, group in PhysicsService:GetRegisteredCollisionGroups() do
		if PhysicsService:CollisionGroupsAreCollidable(GROUP, group.name) then
			PhysicsService:CollisionGroupSetCollidable(GROUP, group.name, false)
		end
	end
end

function BotPathShapes.has(owner: Instance): boolean
	return owners[owner] ~= nil
end

-- As peças já vêm com tamanho e posição, uma vez por dona
function BotPathShapes.add(owner: Instance, parts: { BasePart })
	-- De novo, por algum grupo registrado depois do init
	isolateGroup()
	owners[owner] = true
	for _, part in parts do
		part.CollisionGroup = GROUP
		part.Anchored = true
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Transparency = 1
		part.Parent = folder
	end
	owner.Destroying:Once(function()
		owners[owner] = nil
		for _, part in parts do
			part:Destroy()
		end
	end)
end

function BotPathShapes.init()
	PhysicsService:RegisterCollisionGroup(GROUP)
	isolateGroup()
	folder.Parent = workspace
end

return table.freeze(BotPathShapes)
