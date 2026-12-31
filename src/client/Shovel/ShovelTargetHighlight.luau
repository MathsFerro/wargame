--!strict
-- Contorno no bloco ou na Caixa de Terra que a pá vai atingir. Blocos ganham as arestas de um
-- SelectionBox, que não desenha nada nas faces; a caixa, um Highlight.
-- Em uma faixa do monte e em uma construção de várias peças, o SelectionBox envolve uma peça local
-- invisível, do tamanho da célula mirada ou da construção.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ShovelTargeting = require(script.Parent.ShovelTargeting)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

local RENDER_STEP_NAME = "ShovelTargetHighlight"

type State = {
	_folder: Folder,
	_highlight: Highlight,
	_selectionBox: SelectionBox,
	_volumeMarker: Part,
}

local ShovelTargetHighlight = {}
ShovelTargetHighlight.__index = ShovelTargetHighlight

export type ShovelTargetHighlight = typeof(setmetatable({} :: State, ShovelTargetHighlight))

local function createHighlight(parent: Instance): Highlight
	local settings = ShovelConfig.TargetHighlight
	local highlight = Instance.new("Highlight")
	highlight.OutlineColor = settings.OutlineColor
	highlight.OutlineTransparency = settings.OutlineTransparency
	highlight.FillTransparency = settings.FillTransparency
	highlight.DepthMode = settings.DepthMode
	highlight.Enabled = false
	highlight.Parent = parent

	return highlight
end

local function createSelectionBox(parent: Instance): SelectionBox
	local settings = ShovelConfig.TargetHighlight
	local selectionBox = Instance.new("SelectionBox")
	selectionBox.Color3 = settings.OutlineColor
	selectionBox.Transparency = settings.OutlineTransparency
	selectionBox.LineThickness = settings.BlockLineThickness
	selectionBox.SurfaceTransparency = 1
	selectionBox.Parent = parent

	return selectionBox
end

-- Invisível: uma peça opaca mudaria a textura do bloco, que não se alinha com a da faixa
local function createVolumeMarker(): Part
	local marker = Instance.new("Part")
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.CastShadow = false
	marker.Transparency = 1

	return marker
end

local function setTarget(
	self: ShovelTargetHighlight,
	target: Instance?,
	volume: VolumeModule.Volume?
)
	local marker = self._volumeMarker
	if volume then
		marker.Size = volume.size + Vector3.one * ShovelConfig.TargetHighlight.CellMarkerMargin
		marker.CFrame = volume.cframe
		target = marker
	end
	marker.Parent = if volume then self._folder else nil

	local isBlock = target ~= nil and target:IsA("BasePart")
	self._selectionBox.Adornee = if isBlock then target :: BasePart else nil
	self._highlight.Adornee = if isBlock then nil else target
	self._highlight.Enabled = self._highlight.Adornee ~= nil
end

function ShovelTargetHighlight.new(): ShovelTargetHighlight
	-- Sem Adornee, o Highlight destacaria o pai: a pasta evita que seja o workspace
	local folder = Instance.new("Folder")
	folder.Name = "ShovelTargetHighlight"
	folder.Parent = workspace

	return setmetatable({
		_folder = folder,
		_highlight = createHighlight(folder),
		_selectionBox = createSelectionBox(folder),
		_volumeMarker = createVolumeMarker(),
	}, ShovelTargetHighlight)
end

function ShovelTargetHighlight.start(self: ShovelTargetHighlight, character: Model)
	-- Depois da câmera e do balanço, para mirar de onde o jogador está vendo
	RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Last.Value, function()
		setTarget(self, ShovelTargeting.findHighlightTarget(character))
	end)
end

function ShovelTargetHighlight.stop(self: ShovelTargetHighlight)
	RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
	setTarget(self, nil)
end

function ShovelTargetHighlight.Destroy(self: ShovelTargetHighlight)
	self:stop()
	self._folder:Destroy()
end

return ShovelTargetHighlight
