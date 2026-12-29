--!strict
-- Os pontos com o prompt de pegar, reaproveitados. Ficam no Terrain, e não no objeto do server,
-- para não sumirem junto quando ele sai do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local PROMPT = DroppedWeaponConfig.Prompt

export type Anchor = {
	read attachment: Attachment,
	read prompt: ProximityPrompt,
}

-- Nasce desligado: quem o liga é o NearestPrompt
local function createPrompt(): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT.Name
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.KeyboardKeyCode = PROMPT.KeyCode
	prompt.HoldDuration = PROMPT.HoldDuration
	prompt.MaxActivationDistance = PROMPT.MaxDistance
	-- O boneco que renasce em cima da arma tamparia o prompt. Quem confere a visão é o server
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false

	return prompt
end

local function createAnchor(): Anchor
	local attachment = Instance.new("Attachment")
	local prompt = createPrompt()
	prompt.Parent = attachment

	return table.freeze({ attachment = attachment, prompt = prompt })
end

local pool: ObjectPoolModule.ObjectPool<Anchor> = ObjectPoolModule.new({
	Create = createAnchor,
	OnAcquire = function(anchor: Anchor)
		anchor.attachment.Parent = workspace.Terrain
	end,
	OnRelease = function(anchor: Anchor)
		anchor.prompt.Enabled = false
		anchor.attachment.Parent = nil
	end,
	InitialSize = DroppedWeaponConfig.ClientPromptPoolSize,
})

local DroppedWeaponAnchors = {}

function DroppedWeaponAnchors.acquire(): Anchor
	return pool:Acquire()
end

function DroppedWeaponAnchors.release(anchor: Anchor)
	pool:Release(anchor)
end

return table.freeze(DroppedWeaponAnchors)
