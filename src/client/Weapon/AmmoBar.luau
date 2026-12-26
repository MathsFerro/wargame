--!strict
-- Pente da arma na mão, à direita da mira: uma coluna fina com um risco em forma de bala para cada
-- tiro do pente, que se apagam de cima para baixo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local CONFIG = CombatHudConfig.AmmoBar

type State = {
	_container: Frame,
	_bullets: { { Frame } }, -- de baixo para cima; cada bala tem o estojo e a ponta
	_ammo: number?, -- o que já está pintado
	_opacity: number?,
}

local AmmoBar = {}
AmmoBar.__index = AmmoBar

export type AmmoBar = typeof(setmetatable({} :: State, AmmoBar))

local function createPart(x: number, width: number, parent: Instance): Frame
	local part = Instance.new("Frame")
	part.Position = UDim2.fromOffset(x, 0)
	part.Size = UDim2.fromOffset(width, CONFIG.BulletHeight)
	part.BorderSizePixel = 0
	part.Parent = parent

	return part
end

-- Deitada, com a ponta para a direita. order conta de baixo para cima
local function createBullet(order: number, parent: Instance): { Frame }
	local y = -(order - 1) * (CONFIG.BulletHeight + CONFIG.Spacing)

	local bullet = Instance.new("Frame")
	bullet.Name = "Bullet"
	bullet.AnchorPoint = Vector2.yAxis
	bullet.Position = UDim2.new(0, 0, 1, y)
	bullet.Size = UDim2.new(1, 0, 0, CONFIG.BulletHeight)
	bullet.BackgroundTransparency = 1
	bullet.Parent = parent

	return {
		createPart(0, CONFIG.CaseLength, bullet),
		createPart(CONFIG.CaseLength + CONFIG.TipGap, CONFIG.TipLength, bullet),
	}
end

-- Troca de arma: a coluna passa a ter o tamanho do novo pente
local function resize(self: AmmoBar, magazineSize: number)
	if #self._bullets == magazineSize then
		return
	end

	self._container:ClearAllChildren()
	table.clear(self._bullets)
	self._ammo = nil

	for order = 1, magazineSize do
		table.insert(self._bullets, createBullet(order, self._container))
	end

	local height = magazineSize * (CONFIG.BulletHeight + CONFIG.Spacing) - CONFIG.Spacing
	local width = CONFIG.CaseLength + CONFIG.TipGap + CONFIG.TipLength
	self._container.Size = UDim2.fromOffset(width, height)
end

local function findColor(fraction: number): Color3
	if fraction <= CONFIG.LowFraction then
		return CONFIG.LowColor
	end

	if fraction <= CONFIG.MediumFraction then
		return CONFIG.MediumColor
	end

	return CONFIG.FullColor
end

local function fade(transparency: number, opacity: number): number
	return 1 - (1 - transparency) * opacity
end

local function paint(self: AmmoBar, ammo: number, opacity: number)
	local color = findColor(ammo / #self._bullets)
	for order, parts in self._bullets do
		local isLoaded = order <= ammo
		for _, part in parts do
			part.BackgroundColor3 = if isLoaded then color else CONFIG.SpentColor
			local transparency = if isLoaded
				then CONFIG.Transparency
				else CONFIG.SpentTransparency
			part.BackgroundTransparency = fade(transparency, opacity)
		end
	end
end

-- A tela do pai precisa cobrir a janela inteira, para o centro coincidir com o da mira
function AmmoBar.new(parent: Instance): AmmoBar
	local container = Instance.new("Frame")
	container.Name = "AmmoBar"
	container.AnchorPoint = Vector2.new(0, 0.5)
	container.Position = UDim2.new(0.5, CONFIG.OffsetX, 0.5, 0)
	container.BackgroundTransparency = 1
	container.Visible = false
	container.Parent = parent

	return setmetatable({ _container = container, _bullets = {} }, AmmoBar)
end

-- ammo nil esconde a coluna. opacity vai de 0 (invisível) a 1
function AmmoBar.setAmmo(self: AmmoBar, ammo: number?, magazineSize: number, opacity: number)
	self._container.Visible = ammo ~= nil and opacity > 0
	if ammo == nil then
		return
	end

	resize(self, magazineSize)
	if ammo == self._ammo and opacity == self._opacity then
		return
	end

	self._ammo = ammo
	self._opacity = opacity
	paint(self, ammo, opacity)
end

function AmmoBar.Destroy(self: AmmoBar)
	self._container:Destroy()
end

return AmmoBar
