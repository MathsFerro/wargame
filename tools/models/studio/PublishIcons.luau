-- Publica as miniaturas dos itens como imagens do Roblox.
-- Rode no Studio em modo Edit (barra de comandos ou MCP), com o Rojo conectado, depois de
-- "node tools/models/build.js icons --studio", que deixa em Shared.IconBuild só as que mudaram.
-- Devolve as linhas de tools/models/icon-ids.json das miniaturas publicadas: grave-as e rode o
-- "icons --studio" de novo antes de repetir, para não publicar a mesma imagem duas vezes.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_UPLOADS = 15 -- por execução, para caber no limite do Studio
local ATTEMPTS = 4
local BYTES_PER_RUN = 5 -- quantidade, r, g, b, a
local BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local build = ReplicatedStorage.Shared:FindFirstChild("IconBuild")
assert(build, "sem ReplicatedStorage.Shared.IconBuild: rode o icons com --studio e confira o Rojo")

local base64Values = {}
for index = 1, #BASE64 do
	base64Values[string.byte(BASE64, index)] = index - 1
end

local function decodeBase64(text: string): buffer
	local padding = if string.sub(text, -2) == "==" then 2 elseif string.sub(text, -1) == "=" then 1 else 0
	local size = #text / 4 * 3 - padding
	local bytes = buffer.create(size)
	local offset = 0
	for index = 1, #text, 4 do
		local a, b, c, d = string.byte(text, index, index + 3)
		local group = base64Values[a] * 262144
			+ base64Values[b] * 4096
			+ (base64Values[c] or 0) * 64
			+ (base64Values[d] or 0)
		for shift = 16, 0, -8 do
			if offset < size then
				buffer.writeu8(bytes, offset, bit32.band(bit32.rshift(group, shift), 255))
				offset += 1
			end
		end
	end

	return bytes
end

-- Desfaz as sequências de pixels iguais em um buffer RGBA
local function decodePixels(icon): buffer
	local runs = decodeBase64(icon.Data)
	local pixels = buffer.create(icon.Width * icon.Height * 4)
	local offset = 0
	for run = 0, buffer.len(runs) - BYTES_PER_RUN, BYTES_PER_RUN do
		local count = buffer.readu8(runs, run)
		local color = buffer.readu32(runs, run + 1)
		for _ = 1, count do
			buffer.writeu32(pixels, offset, color)
			offset += 4
		end
	end
	assert(offset == buffer.len(pixels), "os pixels não fecham com o tamanho da imagem")

	return pixels
end

local function publish(itemId: string, icon): string?
	local size = Vector2.new(icon.Width, icon.Height)
	local image = AssetService:CreateEditableImage({ Size = size })
	image:WritePixelsBuffer(Vector2.zero, size, decodePixels(icon))

	local content
	for attempt = 1, ATTEMPTS do
		local ok, result = pcall(function()
			return AssetService:CreatePlatformContentAsync(
				image,
				Enum.AssetType.Image,
				{ Name = `Icon {itemId}` }
			)
		end)
		if ok then
			content = result
			break
		end
		warn(`{itemId}: tentativa {attempt} falhou: {if type(result) == "table" then result.Message else result}`)
		task.wait(15 * attempt)
	end
	image:Destroy()

	return if content then string.match(content.Uri, "%d+") else nil
end

local lines = {}
local uploads = 0
local pending = 0
local failed = 0
for _, module in build:GetChildren() do
	if uploads >= MAX_UPLOADS then
		pending += 1
		continue
	end
	uploads += 1
	local icon = (require)(module:Clone())
	local id = publish(module.Name, icon)
	if id then
		table.insert(lines, `"{module.Name}": \{ "id": "rbxassetid://{id}", "hash": "{icon.Hash}" \},`)
	else
		failed += 1
	end
	task.wait(1)
end

return table.concat(lines, "\n") .. `\npublicadas: {#lines}; falharam: {failed}; faltam: {pending}`
