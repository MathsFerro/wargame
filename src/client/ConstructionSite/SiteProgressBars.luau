--!strict
-- A barra sobre cada obra: um martelo e um gomo por hit, para o time saber que falta bater.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local HammerBar = require(script.Parent.HammerBar)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local BAR = ConstructionSiteConfig.ProgressBar
local BLOCKED_COLOR = ConstructionSiteConfig.BlockedColor

export type ProgressBar = {
	billboard: BillboardGui,
	segments: { Frame },
}

local player = Players.LocalPlayer

local folder = Instance.new("Folder")
folder.Name = "ConstructionSiteBars"
folder.Parent = workspace

local SiteProgressBars = {}

local function createSegments(track: Frame): { Frame }
	local count = ConstructionSiteConfig.HitsRequired
	local segments: { Frame } = {}
	for index = 1, count do
		segments[index] = HammerBar.createFrame(
			UDim2.new(1 / count, -BAR.SegmentGap, 1, 0),
			UDim2.fromScale((index - 1) / count, 0),
			BAR.EmptyColor,
			track
		)
	end

	return segments
end

local function createBar(): ProgressBar
	local bar = HammerBar.create("SiteProgress")
	bar.billboard.StudsOffset = Vector3.zAxis * BAR.TowardCamera

	return { billboard = bar.billboard, segments = createSegments(bar.track) }
end

local pool: ObjectPoolModule.ObjectPool<ProgressBar> = ObjectPoolModule.new({
	Create = createBar,
	OnAcquire = function(bar: ProgressBar)
		bar.billboard.Parent = folder
	end,
	OnRelease = function(bar: ProgressBar)
		bar.billboard.Adornee = nil
		bar.billboard.Parent = nil
	end,
})

function SiteProgressBars.refreshVisibility(bar: ProgressBar, site: BasePart)
	bar.billboard.Enabled = ConstructionSiteModule.isOfTeam(site, player.Team)
end

function SiteProgressBars.acquire(site: BasePart): ProgressBar
	local bar = pool:Acquire()
	bar.billboard.Adornee = site
	bar.billboard.StudsOffsetWorldSpace = Vector3.yAxis
		* math.max(0, BAR.MinHeight - site.Size.Y / 2)
	SiteProgressBars.refreshVisibility(bar, site)

	return bar
end

function SiteProgressBars.release(bar: ProgressBar)
	pool:Release(bar)
end

function SiteProgressBars.paint(bar: ProgressBar, hits: number, isBlocked: boolean)
	local fillColor = if isBlocked then BLOCKED_COLOR else BAR.FillColor
	for index, segment in bar.segments do
		local isFilled = index <= hits
		segment.BackgroundColor3 = if isFilled or isBlocked then fillColor else BAR.EmptyColor
		segment.BackgroundTransparency = if isFilled then 0 else BAR.EmptyTransparency
	end
end

return table.freeze(SiteProgressBars)
