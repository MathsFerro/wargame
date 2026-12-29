--!strict
-- Monta uma bandeira sobre cada marcador do mapa.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local VISUAL = FlagConfig.Visual

local FlagFactory = {}

local function findTeamSettings(name: unknown): typeof(TeamConfig.Teams[1])?
	for _, settings in TeamConfig.Teams do
		if settings.Name == name then
			return settings
		end
	end

	return nil
end

-- O marcador só indica o lugar: não aparece, não bloqueia e não para raios
local function hideMarker(marker: BasePart)
	marker.Transparency = 1
	marker.CanCollide = false
	marker.CanTouch = false
	marker.CanQuery = false
end

-- Não colide nem para tiros
local function createPart(model: Model, name: string, size: Vector3, cframe: CFrame): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Material = VISUAL.Material
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = model

	return part
end

local function createModel(base: CFrame, teamName: string, color: Color3): Model
	local model = Instance.new("Model")
	model.Name = `{teamName}Flag`
	-- O marcador e o prompt precisam dela no client a qualquer distância
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	-- Invisível, no chão: é por ela que a bandeira é movida
	local root = createPart(model, "Root", Vector3.one * 0.2, base)
	root.Transparency = 1
	model.PrimaryPart = root

	local poleHeight = VISUAL.PoleSize.Y
	local pole = createPart(model, "Pole", VISUAL.PoleSize, base * CFrame.new(0, poleHeight / 2, 0))
	pole.Color = VISUAL.PoleColor

	local clothOffset = CFrame.new(
		(VISUAL.PoleSize.X + VISUAL.ClothSize.X) / 2,
		poleHeight - VISUAL.ClothSize.Y / 2,
		0
	)
	local cloth = createPart(model, "Cloth", VISUAL.ClothSize, base * clothOffset)
	cloth.Color = color

	model:SetAttribute(FlagConfig.TeamAttribute, teamName)
	model:SetAttribute(FlagConfig.StateAttribute, FlagConfig.States.Base)
	model:SetAttribute(FlagConfig.HomeAttribute, base.Position)
	model:AddTag(FlagConfig.Tag)
	model.Parent = workspace

	return model
end

-- As bandeiras criadas, pelo nome do time
function FlagFactory.create(): { [string]: Model }
	local models: { [string]: Model } = {}

	for _, marker in CollectionService:GetTagged(FlagConfig.MarkerTag) do
		if not marker:IsDescendantOf(workspace) then
			continue
		end
		if not marker:IsA("BasePart") then
			warn(`[Flag] o marcador {marker:GetFullName()} precisa ser uma Part`)
			continue
		end

		hideMarker(marker)
		local settings = findTeamSettings(marker:GetAttribute(FlagConfig.TeamAttribute))
		if not settings or models[settings.Name] then
			warn(`[Flag] o marcador {marker:GetFullName()} está sem Team válido ou é repetido`)
			continue
		end

		local bottom = marker.Position - Vector3.yAxis * marker.Size.Y / 2
		models[settings.Name] = createModel(CFrame.new(bottom), settings.Name, settings.Color.Color)
	end

	for _, settings in TeamConfig.Teams do
		if not models[settings.Name] then
			warn(`[Flag] time {settings.Name} sem bandeira: falta um {FlagConfig.MarkerTag}`)
		end
	end

	return models
end

return table.freeze(FlagFactory)
