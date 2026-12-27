--!strict
-- O escudo do número de dano, visível e ampliado, para o ícone da caixa e a vinheta. Fica
-- centralizado em parent ou onde Holder for posto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local createShieldIcon = require(script.Parent.Parent.CombatFeedback.createShieldIcon)

local BASE_SIZE = CombatFeedbackConfig.ShieldBadge.Size

-- Size é o tamanho na tela, já ampliado
export type ScaledIcon = { Holder: Frame, Parts: { Frame }, Size: Vector2 }

local function createScaledShieldIcon(parent: Instance, scale: number): ScaledIcon
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(BASE_SIZE.X, BASE_SIZE.Y)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = scale
	uiScale.Parent = holder

	local icon = createShieldIcon(holder, false)
	icon.Container.Visible = true

	return { Holder = holder, Parts = icon.Parts, Size = BASE_SIZE * scale }
end

return createScaledShieldIcon
