--!strict
-- Cria os fantoches parados que mostram o dano levado: um não morre, o outro morre e
-- renasce. Só no Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TestDummyConfig = require(ReplicatedStorage.Shared.TestDummyConfig)

type Settings = {
	Name: string,
	Title: string,
	CFrame: CFrame,
	MaxHealth: number,
	CanDie: boolean,
}

local TestDummyService = {}

local function createLabel(head: BasePart): TextLabel
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(220, 50)
	billboard.StudsOffset = Vector3.new(0, 2, 0)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.Parent = billboard

	billboard.Parent = head

	return label
end

local function watchDamage(humanoid: Humanoid, label: TextLabel, settings: Settings)
	local previousHealth = humanoid.Health
	local totalDamage = 0
	local resetThread: thread? = nil

	local function showIdle()
		label.Text = if settings.CanDie then `HP: {humanoid.Health}` else settings.Title
	end

	local function reset()
		resetThread = nil
		totalDamage = 0
		humanoid.Health = humanoid.MaxHealth
		showIdle()
	end

	showIdle()
	humanoid.HealthChanged:Connect(function(health)
		local damage = previousHealth - health
		previousHealth = health
		if damage <= 0 then
			return
		end

		if settings.CanDie then
			label.Text = `HP: {health}\nDamage: {damage}`
			return
		end

		totalDamage += damage
		label.Text = `Damage: {damage}\nTotal: {totalDamage}`

		if resetThread then
			task.cancel(resetThread)
		end
		resetThread = task.delay(TestDummyConfig.ResetDelay, reset)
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
	dummy:PivotTo(settings.CFrame)

	local label = createLabel(dummy:FindFirstChild("Head") :: BasePart)
	watchDamage(humanoid, label, settings)

	-- O corpo é escondido pelo BodyService; aqui só some o texto e nasce outro
	humanoid.Died:Once(function()
		label.Visible = false
		task.delay(TestDummyConfig.RespawnDelay, function()
			dummy:Destroy()
			createDummy(settings)
		end)
	end)

	dummy.Parent = workspace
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

function TestDummyService.init()
	if not TestDummyConfig.IsEnabled or not RunService:IsStudio() then
		return
	end

	-- A criação do modelo pausa a thread, e não deve atrasar os demais services
	task.spawn(createDummy, TestDummyConfig.Immortal)
	task.spawn(createDummy, TestDummyConfig.Mortal)
	createRow()
end

return table.freeze(TestDummyService)
