--!strict
-- Monta uma pilha de terra sobre cada marcador do mapa.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local DirtPileFactory = {}

local function isTeamName(value: unknown): boolean
	for _, team in TeamConfig.Teams do
		if team.Name == value then
			return true
		end
	end

	return false
end

-- O marcador só indica o lugar: não aparece, não bloqueia e não para raios
local function hideMarker(marker: BasePart)
	marker.Transparency = 1
	marker.CanCollide = false
	marker.CanTouch = false
	marker.CanQuery = false
end

local function createPiece(settings: DirtPileConfig.Piece, base: CFrame): Part
	local part = Instance.new("Part")
	part.Name = "Dirt"
	part.Size = settings.Size
	part.CFrame = base * settings.Offset
	part.Color = DirtPileConfig.Color
	part.Material = DirtPileConfig.Material
	part.Anchored = true
	part:AddTag(DirtPileConfig.Tag)

	return part
end

local function createPile(base: CFrame, teamName: string)
	local pile = Instance.new("Model")
	pile.Name = DirtPileConfig.ModelName
	-- As peças chegam juntas ao client
	pile.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	pile:SetAttribute(DirtPileConfig.TeamAttribute, teamName)
	pile:SetAttribute(DirtPileConfig.BaseAttribute, base)

	for _, settings in DirtPileConfig.Pieces do
		createPiece(settings, base).Parent = pile
	end

	pile.Parent = workspace
end

-- Retorna o time da pilha criada, ou nil se o marcador estiver montado errado
local function buildFromMarker(marker: Instance): string?
	if not marker:IsA("BasePart") then
		warn(`[DirtPile] o marcador {marker:GetFullName()} precisa ser uma Part`)
		return nil
	end

	hideMarker(marker)

	local teamName = marker:GetAttribute(DirtPileConfig.TeamAttribute)
	if not isTeamName(teamName) then
		warn(`[DirtPile] o marcador {marker:GetFullName()} está sem um atributo Team válido`)
		return nil
	end

	createPile(marker.CFrame * CFrame.new(0, -marker.Size.Y / 2, 0), teamName :: string)

	return teamName :: string
end

function DirtPileFactory.create()
	local teamsWithPile: { [string]: boolean } = {}

	for _, marker in CollectionService:GetTagged(DirtPileConfig.MarkerTag) do
		if marker:IsDescendantOf(workspace) then
			local teamName = buildFromMarker(marker)
			if teamName then
				teamsWithPile[teamName] = true
			end
		end
	end

	for _, team in TeamConfig.Teams do
		if not teamsWithPile[team.Name] then
			warn(`[DirtPile] time {team.Name} sem pilha: falta um {DirtPileConfig.MarkerTag}`)
		end
	end
end

return table.freeze(DirtPileFactory)
