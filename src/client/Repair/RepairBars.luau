--!strict
-- A barra de vida sobre as construções danificadas do time, só com o martelo na mão. Poucas ao mesmo
-- tempo, as mais próximas, e a escolha delas é espaçada. Igual no gráfico Low: é informação de jogo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local DamagedConstructions = require(script.Parent.DamagedConstructions)
local HammerBar = require(script.Parent.Parent.ConstructionSite.HammerBar)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local RepairBarGeometry = require(script.Parent.RepairBarGeometry)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local BAR = RepairConfig.Bar
local COMMON = ConstructionSiteConfig.ProgressBar

type RepairBar = {
	billboard: BillboardGui,
	fill: Frame,
	isCovered: boolean, -- pelo último raio
	nextCoverCheck: number,
}
type Candidate = { construction: BasePart, distance: number }

local player = Players.LocalPlayer

local folder = Instance.new("Folder")
folder.Name = "RepairBars"
folder.Parent = workspace

local bars: { [BasePart]: RepairBar } = {}
local nextRefreshTime = 0

local RepairBars = {}

local function createBar(): RepairBar
	local bar = HammerBar.create("RepairHealth")
	local full, origin = UDim2.fromScale(1, 1), UDim2.fromScale(0, 0)
	local empty = HammerBar.createFrame(full, origin, COMMON.EmptyColor, bar.track)
	empty.BackgroundTransparency = COMMON.EmptyTransparency

	return {
		billboard = bar.billboard,
		fill = HammerBar.createFrame(full, origin, BAR.FillColor, bar.track),
		isCovered = false,
		nextCoverCheck = 0,
	}
end

local pool: ObjectPoolModule.ObjectPool<RepairBar> = ObjectPoolModule.new({
	Create = createBar,
	OnAcquire = function(bar: RepairBar)
		bar.nextCoverCheck = 0 -- outra peça: o que se sabia da anterior não vale
		bar.billboard.Parent = folder
	end,
	OnRelease = function(bar: RepairBar)
		bar.billboard.Adornee = nil
		bar.billboard.Parent = nil
	end,
})

local function hasHammer(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return false
	end

	return character:FindFirstChild(BlockPlacementConfig.ToolName) ~= nil
end

local function release(construction: BasePart)
	local bar = bars[construction]
	if bar then
		bars[construction] = nil
		pool:Release(bar)
	end
end

local function releaseAll()
	for construction in bars do
		release(construction)
	end
end

-- As danificadas do time perto da câmera, da mais próxima para a mais distante
local function findCandidates(from: Vector3): { Candidate }
	local candidates: { Candidate } = {}
	for construction in DamagedConstructions.getAll() do
		local distance = (construction.Position - from).Magnitude
		if distance <= COMMON.MaxDistance and RepairModule.isOfTeam(construction, player.Team) then
			table.insert(candidates, { construction = construction, distance = distance })
		end
	end
	table.sort(candidates, function(first: Candidate, second: Candidate)
		return first.distance < second.distance
	end)

	return candidates
end

local function chooseBars(from: Vector3)
	local chosen: { [BasePart]: true } = {}
	for index, candidate in findCandidates(from) do
		if index > BAR.MaxActive then
			break
		end
		chosen[candidate.construction] = true
	end

	for construction in bars do
		if not chosen[construction] then
			release(construction)
		end
	end
	for construction in chosen do
		if not bars[construction] then
			local bar = pool:Acquire()
			bar.billboard.Adornee = construction
			bars[construction] = bar
		end
	end
end

-- Como a barra é trazida para a frente, ela poderia passar de uma parede encostada na peça: o que
-- tampa a peça é conferido até ela, e não até a barra
local function isCovered(construction: BasePart, from: Vector3, anchor: Vector3): boolean
	local result = SceneryModule.castRay(from, anchor - from)

	return result ~= nil
		and ConstructionModule.findRoot(result.Instance :: BasePart) ~= construction
end

-- O raio é espaçado: a posição muda a cada frame, mas o que tampa a peça, não
local function refreshCover(bar: RepairBar, construction: BasePart, from: Vector3, anchor: Vector3)
	local now = os.clock()
	if now < bar.nextCoverCheck then
		return
	end

	bar.nextCoverCheck = now + BAR.CoverCheckInterval
	bar.isCovered = isCovered(construction, from, anchor)
end

local function place(bar: RepairBar, construction: BasePart, camera: CFrame)
	local volume = ConstructionModule.findVolume(construction)
	local anchor = if volume then RepairBarGeometry.findAnchor(volume) else nil
	local point = if volume and anchor
		then RepairBarGeometry.findFrontPoint(volume, anchor, camera)
		else nil
	if not anchor or not point then
		bar.billboard.Enabled = false
		return
	end

	refreshCover(bar, construction, camera.Position, anchor)
	bar.billboard.Enabled = not bar.isCovered
	bar.billboard.StudsOffsetWorldSpace = point - construction.Position
end

local function paint(bar: RepairBar, construction: BasePart)
	local ratio = BlockHealthModule.getHealth(construction)
		/ BlockHealthModule.getMaxHealth(construction)
	bar.fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
	bar.fill.BackgroundColor3 = if DamagedConstructions.isPaused(construction)
		then BAR.PausedColor
		else BAR.FillColor
end

-- A cada frame, depois da câmera
function RepairBars.update()
	local camera = workspace.CurrentCamera
	if not camera or not hasHammer() then
		releaseAll()
		nextRefreshTime = 0
		return
	end

	local now = os.clock()
	if now >= nextRefreshTime then
		nextRefreshTime = now + BAR.RefreshInterval
		chooseBars(camera.CFrame.Position)
	end

	for construction, bar in bars do
		-- Reparada, destruída ou de outro time desde a última escolha
		local isValid = DamagedConstructions.isDamaged(construction)
			and RepairModule.isOfTeam(construction, player.Team)
		if not isValid then
			release(construction)
			continue
		end
		place(bar, construction, camera.CFrame)
		paint(bar, construction)
	end
end

return table.freeze(RepairBars)
