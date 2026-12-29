--!strict
-- Entrada dos Remotes da pá: valida os argumentos, delega ao ShovelService e avisa os golpes aos outros.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

local ShovelService = require(script.Parent.ShovelService)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local shovelHit = events:WaitForChild("ShovelHit") :: RemoteEvent
local shovelSwing = events:WaitForChild("ShovelSwing") :: RemoteEvent
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent

-- Quem golpeou já ouviu o próprio som no client, sem esperar o server
ShovelService.observeSwing(function(swinger: Player)
	for _, player in Players:GetPlayers() do
		if player ~= swinger then
			weaponSound:FireClient(player, swinger.Character, ShovelConfig.ToolName, "Swing")
		end
	end
end)

-- Sem argumentos; o service valida a pá na mão, o saque e a cadência
shovelSwing.OnServerEvent:Connect(ShovelService.swing)

shovelHit.OnServerEvent:Connect(function(player: Player, part: unknown, point: unknown)
	-- Uma faixa do monte destruída antes de o pedido chegar vem como nil
	if part ~= nil and (typeof(part) ~= "Instance" or not part:IsA("BasePart")) then
		return
	end

	if typeof(point) ~= "Vector3" or not VectorModule.isFinite(point) then
		return
	end

	local response = ShovelService.hit(player, part :: BasePart?, point)
	if response.Hit then
		CombatFeedbackService.reportHit(player, response.Hit)
	end
end)
