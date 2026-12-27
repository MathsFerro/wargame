--!strict
-- Contorno no bloco ou na pilha que a pá vai atingir. Um único Highlight, que troca de alvo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ShovelTargeting = require(script.Parent.ShovelTargeting)

local RENDER_STEP_NAME = "ShovelTargetHighlight"

type State = {
	_folder: Folder,
	_highlight: Highlight,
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

local function setTarget(self: ShovelTargetHighlight, target: Instance?)
	self._highlight.Adornee = target
	self._highlight.Enabled = target ~= nil
end

function ShovelTargetHighlight.new(): ShovelTargetHighlight
	-- Sem Adornee, o Highlight destacaria o pai: a pasta evita que seja o workspace
	local folder = Instance.new("Folder")
	folder.Name = "ShovelTargetHighlight"
	folder.Parent = workspace

	return setmetatable({
		_folder = folder,
		_highlight = createHighlight(folder),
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
