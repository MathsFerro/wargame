--!strict
-- A cada escudo recebido, um brilho azul suave nas bordas e escudos que sobem da parte de baixo
-- da tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local ShieldBoxConfig = require(ReplicatedStorage.Shared.ShieldBoxConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local createScaledShieldIcon = require(script.Parent.createScaledShieldIcon)
local createScreenEdges = require(script.Parent.Parent.CombatFeedback.createScreenEdges)

local CONFIG = ShieldBoxConfig.Vignette

type State = {
	_screen: ScreenGui,
	_strength: SpringModule.Spring<number>,
	_rise: SpringModule.Spring<number>,
}

local ShieldVignette = {}
ShieldVignette.__index = ShieldVignette

export type ShieldVignette = typeof(setmetatable({} :: State, ShieldVignette))

-- Os escudos e todas as peças deles
local function createIcons(parent: Instance): ({ Frame }, { Frame })
	local holders: { Frame } = {}
	local parts: { Frame } = {}
	for _ in CONFIG.IconPositions do
		local icon = createScaledShieldIcon(parent, CONFIG.IconScale)
		table.insert(holders, icon.Holder)
		for _, part in icon.Parts do
			table.insert(parts, part)
		end
	end

	return holders, parts
end

-- progress 0 é a partida, abaixo do lugar; 1, o fim da subida
local function placeIcons(holders: { Frame }, progress: number)
	for index, holder in holders do
		local position = CONFIG.IconPositions[index]
		local offset = CONFIG.RiseDistance * (1 - progress)
		holder.Position = UDim2.fromScale(position.X, position.Y + offset)
	end
end

function ShieldVignette.new(playerGui: Instance): ShieldVignette
	local screen = Instance.new("ScreenGui")
	screen.Name = "ShieldFeedback"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.DisplayOrder = -1 -- atrás do HUD
	screen.Enabled = false
	screen.Parent = playerGui

	local edges = createScreenEdges(screen, CONFIG.Color, CONFIG.EdgeSize)
	-- Só os escudos crescem com a tela; as bordas já são proporcionais a ela
	local iconHolders, iconParts = createIcons(ScreenScaleModule.createRoot(screen))

	local strength = SpringModule.new(0, CONFIG.Spring)
	strength:Bind(function(value)
		for _, frame in edges do
			frame.BackgroundTransparency = 1 - (1 - CONFIG.EdgeTransparency) * value
		end
		for _, part in iconParts do
			part.BackgroundTransparency = math.clamp(1 - value, 0, 1)
		end
		-- Apagado o brilho, a tela deixa de ser desenhada até o próximo escudo
		if strength:IsAtRest() then
			screen.Enabled = false
		end
	end)

	local rise = SpringModule.new(0, CONFIG.RiseSpring)
	rise:Bind(function(progress)
		placeIcons(iconHolders, progress)
	end)
	placeIcons(iconHolders, 0)

	return setmetatable({ _screen = screen, _strength = strength, _rise = rise }, ShieldVignette)
end

function ShieldVignette.flash(self: ShieldVignette)
	self._screen.Enabled = true
	self._strength:SetPosition(1)
	self._strength:SetTarget(0)
	self._rise:SetPosition(0)
	self._rise:SetTarget(1)
end

function ShieldVignette.clear(self: ShieldVignette)
	self._screen.Enabled = false
end

function ShieldVignette.Destroy(self: ShieldVignette)
	self._strength:Destroy()
	self._rise:Destroy()
	self._screen:Destroy()
end

return ShieldVignette
