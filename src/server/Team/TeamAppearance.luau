--!strict
-- Pinta o corpo na cor do time. Cabeça, rosto, chapéus e cabelo são mantidos.

local BODY_COLOR_PROPERTIES = {
	"TorsoColor3",
	"LeftArmColor3",
	"RightArmColor3",
	"LeftLegColor3",
	"RightLegColor3",
}
local UNPAINTED_PARTS = { Head = true, HumanoidRootPart = true }

local TeamAppearance = {}

-- Roupas clássicas, roupas em camadas e malhas do R6 cobririam a cor
local function isClothing(item: Instance): boolean
	if item:IsA("Clothing") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") then
		return true
	end

	return item:IsA("Accoutrement") and item:FindFirstChildWhichIsA("WrapLayer", true) ~= nil
end

local function paintPart(part: BasePart, color: Color3)
	part.Color = color

	if part:IsA("MeshPart") then
		part.TextureID = ""
	end

	for _, child in part:GetChildren() do
		if child:IsA("SurfaceAppearance") then
			child:Destroy()
		end
	end
end

-- O BodyColors reaplica as cores dele sobre as partes, então precisa mudar junto
local function paintBodyColors(bodyColors: BodyColors, color: Color3)
	for _, property in BODY_COLOR_PROPERTIES do
		(bodyColors :: any)[property] = color
	end
end

function TeamAppearance.apply(character: Model, color: Color3)
	for _, child in character:GetChildren() do
		if isClothing(child) then
			child:Destroy()
		elseif child:IsA("BodyColors") then
			paintBodyColors(child, color)
		elseif child:IsA("BasePart") and not UNPAINTED_PARTS[child.Name] then
			paintPart(child, color)
		end
	end
end

return table.freeze(TeamAppearance)
