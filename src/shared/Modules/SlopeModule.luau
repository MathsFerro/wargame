--!strict
-- As encostas lisas do morro são WedgeParts e os morrinhos do chão são esferas enterradas, e as
-- consultas de volume do Roblox olham a caixa envolvente delas, que inclui o ar acima da
-- superfície. Aqui se confere a superfície de verdade.

local BlockConfig = require(script.Parent.Parent.BlockConfig)

local SlopeModule = {}

-- O ponto da caixa mais perto do centro da esfera está dentro do raio dela
local function touchesBump(part: BasePart, cframe: CFrame, size: Vector3): boolean
	local center = cframe:PointToObjectSpace(part.Position)
	local closest = center:Max(-size / 2):Min(size / 2)

	return (center - closest).Magnitude < part.Size.X / 2
end

-- Se a caixa passa para baixo da superfície de part. Só vale para quem já está dentro da caixa
-- envolvente dela; qualquer peça que não seja encosta nem morrinho conta como tocada
function SlopeModule.touches(part: BasePart, cframe: CFrame, size: Vector3): boolean
	if part:HasTag(BlockConfig.Mound.BumpTag) then
		return touchesBump(part, cframe, size)
	end
	if not part:HasTag(BlockConfig.Mound.SlopeTag) then
		return true
	end

	local half = size / 2
	local slope = part.Size
	for _, x in { -half.X, half.X } do
		for _, y in { -half.Y, half.Y } do
			for _, z in { -half.Z, half.Z } do
				local corner = part.CFrame:PointToObjectSpace(cframe * Vector3.new(x, y, z))
				local depth = math.clamp(corner.Z, -slope.Z / 2, slope.Z / 2)
				-- Na WedgePart a superfície sobe de -Z para +Z, passando pelo centro
				if corner.Y < depth * slope.Y / slope.Z then
					return true
				end
			end
		end
	end

	return false
end

return table.freeze(SlopeModule)
