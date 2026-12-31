--!strict
-- Cria os fantoches parados para testar o dano e a identificação dos times: um não morre, os
-- outros morrem e renascem. Só no Studio e sem os bots, que já servem de alvo.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AppearanceService = require(script.Parent.Parent.Appearance.AppearanceService)
local BotService = require(script.Parent.Parent.Bot.BotService)
local DroppedWeaponService = require(script.Parent.Parent.DroppedWeapon.DroppedWeaponService)
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local GearService = require(script.Parent.Parent.Gear.GearService)
local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)
local ShieldService = require(script.Parent.Parent.Shield.ShieldService)
local TestDummyConfig = require(ReplicatedStorage.Shared.TestDummyConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

type Settings = {
	Name: string,
	Title: string,
	CFrame: CFrame,
	MaxHealth: number,
	CanDie: boolean,
	Team: string?,
}

-- Os que não fazem parte da fileira
local SINGLE_DUMMIES: { Settings } = { TestDummyConfig.Immortal, TestDummyConfig.Mortal }

local TestDummyService = {}

local function isEnabled(): boolean
	return TestDummyConfig.IsEnabled and RunService:IsStudio() and not BotService.isEnabled()
end

local function createLabel(head: BasePart): TextLabel
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(220, 50)
	billboard.StudsOffset = Vector3.new(0, 2, 0)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.FontFace = UiConfig.Font
	label.TextSize = 18
	label.Parent = billboard

	billboard.Parent = head

	return label
end

-- O escudo cheio de nascimento, que os jogadores não têm, é o que permite testar o efeito
local function grantShield(dummy: Model)
	ShieldService.grant(dummy, HealthConfig.Shield.MaxPoints)
end

local function watchHealth(dummy: Model, humanoid: Humanoid, label: TextLabel, settings: Settings)
	local previousHealth = humanoid.Health
	local resetThread: thread? = nil

	local function showIdle()
		label.Text = if settings.CanDie then `HP: {humanoid.Health}` else settings.Title
	end

	local function reset()
		resetThread = nil
		humanoid.Health = humanoid.MaxHealth
		grantShield(dummy)
		showIdle()
	end

	-- O imortal volta ao estado inicial depois de um tempo sem apanhar
	local function scheduleReset()
		if resetThread then
			task.cancel(resetThread)
		end
		resetThread = task.delay(TestDummyConfig.ResetDelay, reset)
	end

	-- Golpe só no escudo não muda a vida, mas também adia a volta
	local previousShield = ShieldModule.read(dummy)
	dummy:GetAttributeChangedSignal(HealthConfig.Shield.CharacterAttribute):Connect(function()
		local shield = ShieldModule.read(dummy)
		local hasTakenDamage = shield < previousShield
		previousShield = shield
		if hasTakenDamage and not settings.CanDie then
			scheduleReset()
		end
	end)

	showIdle()
	humanoid.HealthChanged:Connect(function(health)
		local hasTakenDamage = health < previousHealth
		previousHealth = health
		if not hasTakenDamage then
			return
		end

		if settings.CanDie then
			showIdle()
			return
		end

		scheduleReset()
	end)
end

local function createDummy(settings: Settings)
	local dummy = Players:CreateHumanoidModelFromDescriptionAsync(
		Instance.new("HumanoidDescription"),
		Enum.HumanoidRigType.R6
	)
	dummy.Name = settings.Name

	local humanoid = dummy:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.MaxHealth = settings.MaxHealth
	humanoid.Health = settings.MaxHealth
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	-- O script de vida padrão não vem junto, então a vida só volta pelo que está aqui
	local root = dummy:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	-- O pivô do modelo é a cabeça, e o CFrame da config é o da raiz
	dummy:PivotTo(settings.CFrame * root.CFrame:ToObjectSpace(dummy:GetPivot()))

	local label = createLabel(dummy:FindFirstChild("Head") :: BasePart)
	grantShield(dummy)
	watchHealth(dummy, humanoid, label, settings)

	-- O corpo é escondido pelo BodyService; aqui só some o texto e nasce outro
	humanoid.Died:Once(function()
		label.Visible = false
		DroppedWeaponService.dropRandom(dummy)
		task.delay(TestDummyConfig.RespawnDelay, function()
			dummy:Destroy()
			createDummy(settings)
		end)
	end)

	if settings.Team then
		-- Persistente como os personagens: o client não perde as peças com o streaming
		dummy.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		dummy:SetAttribute(TestDummyConfig.TeamAttribute, settings.Team)
		CollectionService:AddTag(dummy, TestDummyConfig.TeamTag)
	end

	CollectionService:AddTag(dummy, TestDummyConfig.Tag)
	AppearanceService.dress(dummy)
	dummy.Parent = workspace
	GearService.equip(dummy, settings.Team or GearConfig.DummyTeamName)
end

local function createRow()
	local row = TestDummyConfig.Row
	local mortal = TestDummyConfig.Mortal

	for index = 1, row.Count do
		local offset = (index - (row.Count + 1) / 2) * row.Spacing
		local position = row.Center + Vector3.xAxis * offset
		local settings = table.clone(mortal)
		-- Todos olham para a frente, e não para o mesmo ponto, para a fileira ficar reta
		settings.CFrame = CFrame.lookAt(position, position - Vector3.zAxis)

		task.spawn(createDummy, settings)
	end
end

-- Quantos fantoches o init cria
function TestDummyService.getDummyCount(): number
	if not isEnabled() then
		return 0
	end

	return #SINGLE_DUMMIES + #TestDummyConfig.TeamDummies + TestDummyConfig.Row.Count
end

function TestDummyService.init()
	if not isEnabled() then
		return
	end

	-- A criação do modelo pausa a thread, e não deve atrasar os demais services
	for _, settings in SINGLE_DUMMIES do
		task.spawn(createDummy, settings)
	end
	for _, settings in TestDummyConfig.TeamDummies do
		task.spawn(createDummy, settings)
	end
	createRow()
end

return table.freeze(TestDummyService)
