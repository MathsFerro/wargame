--!strict
-- Um gomo da nuvem: uma bola opaca, que tampa a visão, coberta por texturas de fumaça sempre
-- viradas para a câmera. Sem partículas, que o Roblox reduz nos gráficos baixos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SmokeConfig = require(ReplicatedStorage.Shared.SmokeConfig)

local SPRITE = SmokeConfig.Sprite

type State = {
	_ball: Part?, -- os fiapos de borda não têm
	_anchor: Part,
	_billboard: BillboardGui,
	_images: { ImageLabel },
	_layers: { SmokeConfig.SpriteLayer },
	-- O último valor gravado, para não regravar o que não mudou
	_radius: number,
	_transparency: number,
}

local SmokePuff = {}
SmokePuff.__index = SmokePuff

export type SmokePuff = typeof(setmetatable({} :: State, SmokePuff))

local function createPart(parent: Instance): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent

	return part
end

local function createBall(parent: Instance): Part
	local ball = createPart(parent)
	ball.Shape = Enum.PartType.Ball
	-- Sem Neon nem vidro, que mudam com o nível gráfico
	ball.Material = Enum.Material.SmoothPlastic

	return ball
end

local function createImage(parent: Instance, order: number): ImageLabel
	local image = Instance.new("ImageLabel")
	image.AnchorPoint = Vector2.one / 2
	image.BackgroundTransparency = 1
	image.Image = SPRITE.Texture
	image.ZIndex = order
	image.Parent = parent

	return image
end

-- index varia o giro das texturas, para os gomos não ficarem iguais
function SmokePuff.new(parent: Instance, index: number, isOpaque: boolean): SmokePuff
	local layers = if isOpaque then SPRITE.Layers else SPRITE.WispLayers
	local anchor = createPart(parent)
	anchor.Transparency = 1
	anchor.Size = Vector3.one

	local billboard = Instance.new("BillboardGui")
	billboard.LightInfluence = 0 -- a mesma cor em qualquer gráfico e iluminação
	billboard.Parent = anchor

	local images = {}
	for order, layer in layers do
		local image = createImage(billboard, order)
		image.Position = UDim2.fromScale(0.5, 0.5 - layer.Lift)
		image.Size = UDim2.fromScale(layer.Scale, layer.Scale)
		image.Rotation = (index * SPRITE.RotationStep + layer.Rotation) % 360
		table.insert(images, image)
	end

	return setmetatable({
		_ball = if isOpaque then createBall(parent) else nil,
		_anchor = anchor,
		_billboard = billboard,
		_images = images,
		_layers = layers,
		_radius = -1,
		_transparency = -1,
	}, SmokePuff)
end

-- color é o tom do gomo; as camadas com Lighten puxam dele para o branco
function SmokePuff.paint(self: SmokePuff, color: Color3)
	if self._ball then
		self._ball.Color = color
	end
	for order, image in self._images do
		image.ImageColor3 = color:Lerp(Color3.new(1, 1, 1), self._layers[order].Lighten)
	end
end

local function resize(self: SmokePuff, radius: number)
	if self._radius == radius then
		return
	end
	self._radius = radius

	if self._ball then
		self._ball.Size = Vector3.one * radius * 2 * SPRITE.BallScale
	end
	self._billboard.Size = UDim2.fromScale(radius * SPRITE.Scale, radius * SPRITE.Scale)
	-- O Size tem um mínimo: sem raio, o gomo precisa sumir
	self._billboard.Enabled = radius > 0
end

local function fade(self: SmokePuff, transparency: number)
	if self._transparency == transparency then
		return
	end
	self._transparency = transparency

	for order, image in self._images do
		local base = self._layers[order].Transparency
		image.ImageTransparency = base + (1 - base) * transparency
	end
end

-- Onde quem chama deve juntar as peças a mover, para um único BulkMoveTo por nuvem
export type Moves = { parts: { BasePart }, frames: { CFrame } }

local function move(moves: Moves, part: BasePart, position: Vector3)
	table.insert(moves.parts, part)
	table.insert(moves.frames, CFrame.new(position))
end

-- Atualiza o gomo e anota para onde ele vai. A textura fica na linha até a câmera, à frente da
-- bola: um deslocamento pelo BillboardGui escorregaria nas bordas da tela
function SmokePuff.update(
	self: SmokePuff,
	center: Vector3,
	radius: number,
	transparency: number,
	cameraPosition: Vector3,
	moves: Moves
)
	resize(self, radius)
	fade(self, transparency)

	if self._ball then
		self._ball.Transparency = if radius > 0 then transparency else 1
		move(moves, self._ball, center)
	end

	local toCamera = cameraPosition - center
	local distance = toCamera.Magnitude
	local depth = math.min(radius * SPRITE.Depth, distance * SPRITE.MaxDepthShare)
	local front = if distance > 0 then center + toCamera.Unit * depth else center
	move(moves, self._anchor, front)
end

-- angle em graus, só na última camada: dá o revolver sem redesenhar todas
function SmokePuff.turn(self: SmokePuff, index: number, angle: number)
	local order = #self._images
	local base = index * SPRITE.RotationStep + self._layers[order].Rotation
	self._images[order].Rotation = (base + angle) % 360
end

return SmokePuff
