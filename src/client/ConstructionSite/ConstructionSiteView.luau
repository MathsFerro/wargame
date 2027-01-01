--!strict
-- O que o client mostra de uma obra: a peça transparente, que fica mais nítida e balança a cada hit,
-- avermelha com o lugar ocupado e pisca antes de sumir. Igual no gráfico Low: é informação de jogo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local SiteModels = require(script.Parent.SiteModels)
local SiteProgressBars = require(script.Parent.SiteProgressBars)
local SiteSounds = require(script.Parent.SiteSounds)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local BLINK = ConstructionSiteConfig.Blink
local HIT = ConstructionSiteConfig.HitSpring

type State = {
	_site: BasePart,
	_model: SiteModels.SiteModel,
	_bar: SiteProgressBars.ProgressBar,
	_spring: SpringModule.Spring<number>,
	_isFaded: boolean, -- na metade apagada do pisca
	_connections: { RBXScriptConnection },
}

local ConstructionSiteView = {}
ConstructionSiteView.__index = ConstructionSiteView

export type ConstructionSiteView = typeof(setmetatable({} :: State, ConstructionSiteView))

local function getTransparency(self: ConstructionSiteView): number
	if self._isFaded then
		return BLINK.Transparency
	end

	local hits = self._site:GetAttribute(ConstructionSiteConfig.HitsAttribute) :: number? or 0
	local steps = ConstructionSiteConfig.Transparencies

	return steps[math.min(hits + 1, #steps)]
end

local function paint(self: ConstructionSiteView)
	local isBlocked = self._site:GetAttribute(ConstructionSiteConfig.BlockedAttribute) == true
	local hits = self._site:GetAttribute(ConstructionSiteConfig.HitsAttribute) :: number? or 0
	SiteModels.paint(self._model, getTransparency(self), isBlocked)
	SiteProgressBars.paint(self._bar, hits, isBlocked)
end

local function onHit(self: ConstructionSiteView)
	paint(self)
	self._spring:SetPosition(0)
	self._spring:Impulse(HIT.Impulse)
	SiteSounds.playHit(self._site.Position)
end

function ConstructionSiteView.new(
	site: BasePart,
	construction: ConstructionConfig.Construction
): ConstructionSiteView
	local model = SiteModels.acquire(construction)
	local self = setmetatable({
		_site = site,
		_model = model,
		_bar = SiteProgressBars.acquire(site),
		_spring = SpringModule.new(0, {
			Frequency = HIT.Frequency,
			DampingRatio = HIT.DampingRatio,
		}),
		_isFaded = false,
		_connections = {} :: { RBXScriptConnection },
	}, ConstructionSiteView)

	self._spring:Bind(function(impact)
		SiteModels.place(model, site.CFrame * CFrame.new(0, -impact * HIT.Distance, 0))
	end)
	SiteModels.place(model, site.CFrame)
	paint(self)

	local hitsChanged = site:GetAttributeChangedSignal(ConstructionSiteConfig.HitsAttribute)
	local blockChanged = site:GetAttributeChangedSignal(ConstructionSiteConfig.BlockedAttribute)
	table.insert(
		self._connections,
		hitsChanged:Connect(function()
			onHit(self)
		end)
	)
	table.insert(
		self._connections,
		blockChanged:Connect(function()
			paint(self)
		end)
	)

	return self
end

-- now é o relógio do server, o mesmo do prazo
function ConstructionSiteView.update(self: ConstructionSiteView, now: number)
	SiteProgressBars.refreshVisibility(self._bar, self._site)

	local expiresAt = self._site:GetAttribute(ConstructionSiteConfig.ExpiresAtAttribute) :: number?
	local remaining = if expiresAt then expiresAt - now else math.huge
	local isFaded = remaining <= BLINK.Duration
		and math.floor(remaining * BLINK.Frequency * 2) % 2 == 0
	if isFaded == self._isFaded then
		return
	end

	self._isFaded = isFaded
	paint(self)
end

function ConstructionSiteView.Destroy(self: ConstructionSiteView)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	self._spring:Destroy()
	SiteModels.release(self._model)
	SiteProgressBars.release(self._bar)
end

return ConstructionSiteView
