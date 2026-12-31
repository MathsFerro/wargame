--!strict
-- Sinais de "+" que sobem do chão dentro das áreas de cura, reaproveitados por Object Pool.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local CONFIG = MedKitConfig.Plus

type Sign = {
	attachment: Attachment,
	label: TextLabel,
	start: Vector3,
	age: number,
}

local active: { [Sign]: boolean } = {}

local function createSign(): Sign
	local attachment = Instance.new("Attachment")
	attachment.Name = "MedKitPlus"

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(CONFIG.Size, CONFIG.Size)
	billboard.LightInfluence = 0
	billboard.Parent = attachment

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.Text = "+"
	label.TextColor3 = CONFIG.Color
	label.TextScaled = true
	label.Parent = billboard

	return { attachment = attachment, label = label, start = Vector3.zero, age = 0 }
end

local pool = ObjectPoolModule.new({
	Create = createSign,
	OnAcquire = function(sign: Sign)
		sign.age = 0
		sign.label.TextTransparency = 1
		sign.attachment.Parent = workspace.Terrain
	end,
	OnRelease = function(sign: Sign)
		sign.attachment.Parent = nil
	end,
	InitialSize = CONFIG.PoolSize,
})

local PlusSigns = {}

function PlusSigns.emit(position: Vector3)
	local sign = pool:Acquire()
	sign.start = position
	-- O Terrain fica na origem: a posição do Attachment é a do mundo
	sign.attachment.Position = position
	active[sign] = true
end

-- Aparece e some suavemente enquanto sobe
function PlusSigns.step(deltaTime: number)
	for sign in active do
		sign.age += deltaTime
		local progress = sign.age / CONFIG.Lifetime
		if progress >= 1 then
			active[sign] = nil
			pool:Release(sign)
			continue
		end

		sign.attachment.Position = sign.start + Vector3.yAxis * (CONFIG.Rise * progress)
		local strength = math.sin(progress * math.pi)
		sign.label.TextTransparency = 1 - (1 - CONFIG.Transparency) * strength
	end
end

return table.freeze(PlusSigns)
