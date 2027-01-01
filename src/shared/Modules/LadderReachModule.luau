--!strict
-- A escada ao alcance de um personagem e onde ele está em relação a ela. O server e a subida, que roda
-- no client, fazem a mesma conta.

local BlockSpaceModule = require(script.Parent.BlockSpaceModule)
local ConstructionModule = require(script.Parent.ConstructionModule)
local LadderConfig = require(script.Parent.Parent.LadderConfig)

export type Contact = {
	frame: CFrame, -- o centro da escada, com o +Z para o lado de quem sobe
	depth: number, -- da face da frente dela até a raiz do personagem
	rise: number, -- dos pés ao topo dela; negativo abaixo dele
}

-- Busca ampla em volta da raiz. Precisa alcançar o último degrau com os pés no topo da escada
local SEARCH_SIZE = Vector3.new(4, 8, 4)

local REACH = LadderConfig.Reach

local LadderReachModule = {}

-- Só pela frente: quem está do outro lado da parede não alcança a escada
local function findContact(ladder: BasePart, root: BasePart, feet: number): Contact?
	local construction = ConstructionModule.find(ladder)
	local volume = ConstructionModule.findVolume(ladder)
	if not construction or not construction.NeedsFace or not volume then
		return nil
	end

	local offset = volume.cframe:PointToObjectSpace(root.Position)
	local halfSize = volume.size / 2
	local contact = {
		frame = volume.cframe,
		depth = offset.Z - halfSize.Z,
		rise = feet - volume.cframe.Y - halfSize.Y,
	}
	local isInReach = math.abs(offset.X) <= halfSize.X + REACH.Side
		and offset.Z >= 0
		and contact.depth <= REACH.Depth
		and offset.Y >= -halfSize.Y
		and contact.rise <= REACH.Top

	return if isInReach then contact else nil
end

-- Entre escadas empilhadas, a mais alta ao alcance: só o topo dela é o fim da subida
function LadderReachModule.find(character: Model, root: BasePart): Contact?
	local feet = BlockSpaceModule.getFeetHeight(character, root)

	local best: Contact? = nil
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(root.Position), SEARCH_SIZE) do
		local contact = findContact(ConstructionModule.findRoot(part), root, feet)
		if contact and (not best or contact.rise < best.rise) then
			best = contact
		end
	end

	return best
end

return table.freeze(LadderReachModule)
