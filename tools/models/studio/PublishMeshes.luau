-- Publica as malhas dos itens e monta os modelos em ReplicatedStorage.Models.Items.
-- Rode no Studio em modo Edit (barra de comandos ou MCP), com o Rojo conectado, depois de
-- "node tools/models/build.js export --studio". Só as peças cujo Hash mudou são publicadas.
-- Devolve as linhas de tools/models/mesh-ids.json das peças publicadas.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UNIT = 1000
local MAX_UPLOADS = 12 -- por execução, para caber no limite do Studio

local build = ReplicatedStorage.Shared:FindFirstChild("MeshBuild")
assert(build, "sem ReplicatedStorage.Shared.MeshBuild: rode o export com --studio e confira o Rojo")

local function getFolder(parent: Instance, name: string, className: string): Instance
	local folder = parent:FindFirstChild(name)
	if not folder then
		folder = Instance.new(className)
		folder.Name = name
		folder.Parent = parent
	end

	return folder
end

local items = getFolder(getFolder(ReplicatedStorage, "Models", "Folder"), "Items", "Folder")

local function buildMesh(piece): EditableMesh
	local mesh = AssetService:CreateEditableMesh()
	local vertices = {}
	for index = 1, #piece.V, 3 do
		local position = Vector3.new(piece.V[index], piece.V[index + 1], piece.V[index + 2]) / UNIT
		table.insert(vertices, mesh:AddVertex(position))
	end
	local colors = {}
	for index, hex in piece.Colors do
		colors[index] = mesh:AddColor(Color3.fromHex(hex), 1)
	end
	for index = 1, #piece.F, 4 do
		local a, b, c = vertices[piece.F[index]], vertices[piece.F[index + 1]], vertices[piece.F[index + 2]]
		local face = mesh:AddTriangle(a, b, c)
		local pa, pb, pc = mesh:GetPosition(a), mesh:GetPosition(b), mesh:GetPosition(c)
		local normal = mesh:AddNormal((pb - pa):Cross(pc - pa).Unit)
		mesh:SetFaceNormals(face, { normal, normal, normal })
		local color = colors[piece.F[index + 3]]
		mesh:SetFaceColors(face, { color, color, color })
	end

	return mesh
end

local function publish(itemId: string, piece): MeshPart
	local mesh = buildMesh(piece)
	local content
	for attempt = 1, 6 do
		local ok, result = pcall(function()
			return AssetService:CreatePlatformContentAsync(
				mesh,
				Enum.AssetType.Mesh,
				{ Name = `LowPoly {itemId} {piece.Name}` }
			)
		end)
		if ok then
			content = result
			break
		end
		warn(`{itemId}/{piece.Name}: tentativa {attempt} falhou: {result}`)
		task.wait(15 * attempt)
	end
	mesh:Destroy()
	assert(content, `{itemId}/{piece.Name}: não foi possível publicar`)

	local part = AssetService:CreateMeshPartAsync(content, {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
	})
	part.Name = piece.Name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1)
	part.CFrame = CFrame.new(piece.Center)
	part:SetAttribute("Hash", piece.Hash)

	return part
end

local lines = {}
local uploads = 0
local pending = 0
for _, module in build:GetChildren() do
	local model = getFolder(items, module.Name, "Model")
	for _, piece in (require)(module:Clone()) do
		local current = model:FindFirstChild(piece.Name)
		if current and current:GetAttribute("Hash") == piece.Hash then
			continue
		end
		if uploads >= MAX_UPLOADS then
			pending += 1
			continue
		end
		uploads += 1
		local part = publish(module.Name, piece)
		if current then
			current:Destroy()
		end
		part.Parent = model
		local id = string.match(part.MeshId, "%d+")
		table.insert(lines, `"{module.Name}/{piece.Name}": \{ "id": "rbxassetid://{id}", "hash": "{piece.Hash}" \},`)
		task.wait(1)
	end
end

return table.concat(lines, "\n") .. `\npublicadas: {uploads}; faltam: {pending}`
