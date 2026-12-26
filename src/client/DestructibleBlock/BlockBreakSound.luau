--!strict
-- Som de terra quebrada, tocado na posição do bloco: só quem está perto escuta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)

local settings = BlockConfig.DigSound

type Emitter = {
	attachment: Attachment,
	sounds: { Sound }, -- um clone por variação
}

local emitterPool: ObjectPoolModule.ObjectPool<Emitter>

-- Os sons são montados no Studio e não vêm do Rojo
local function findTemplates(): { Sound }
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local folder = sounds and sounds:FindFirstChild(settings.FolderName)
	local templates: { Sound } = {}

	for _, child in if folder then folder:GetChildren() else {} do
		if child:IsA("Sound") then
			table.insert(templates, child)
		end
	end

	return templates
end

local function createSound(template: Sound, emitter: Emitter): Sound
	local sound = template:Clone()
	sound.Looped = false
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = settings.MinDistance
	sound.RollOffMaxDistance = settings.MaxDistance
	sound.Parent = emitter.attachment
	SoundGroups.assignSfx(sound)
	sound.Ended:Connect(function()
		emitterPool:Release(emitter)
	end)

	return sound
end

local function createEmitter(): Emitter
	local emitter: Emitter = { attachment = Instance.new("Attachment"), sounds = {} }
	for _, template in findTemplates() do
		table.insert(emitter.sounds, createSound(template, emitter))
	end

	return emitter
end

emitterPool = ObjectPoolModule.new({
	Create = createEmitter,
	OnAcquire = function(emitter: Emitter)
		-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
		emitter.attachment.Parent = workspace.Terrain
	end,
	OnRelease = function(emitter: Emitter)
		emitter.attachment.Parent = nil
	end,
})

local BlockBreakSound = {}

function BlockBreakSound.play(position: Vector3)
	if #findTemplates() == 0 then
		warn(`Nenhum Sound em ReplicatedStorage.Sounds.{settings.FolderName}`)
		return
	end

	local emitter = emitterPool:Acquire()
	emitter.attachment.WorldPosition = position
	emitter.sounds[math.random(#emitter.sounds)]:Play()
end

return table.freeze(BlockBreakSound)
