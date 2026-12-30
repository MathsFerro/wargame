--!strict
-- Entrada do zoom da luneta: o scroll no PC e a pinça com dois dedos no toque.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Dedos na tela fora de botões e do analógico, os únicos que valem para a pinça
local fingers: { InputObject } = {}
local thumbstickFinger: InputObject? = nil
local lastDistance: number? = nil

-- O analógico dinâmico do Roblox não marca o toque como processado
local function isOnThumbstick(position: Vector3): boolean
	local touchGui = playerGui:FindFirstChild("TouchGui")
	local frame = touchGui and touchGui:FindFirstChild("DynamicThumbstickFrame", true)
	if not frame or not frame:IsA("GuiObject") or not frame.Visible then
		return false
	end

	local minimum = frame.AbsolutePosition
	local maximum = minimum + frame.AbsoluteSize

	return position.X >= minimum.X
		and position.Y >= minimum.Y
		and position.X <= maximum.X
		and position.Y <= maximum.Y
end

local function measurePinch(): number?
	local first, second = fingers[1], fingers[2]
	if not first or not second then
		return nil
	end

	return (first.Position - second.Position).Magnitude
end

local function onInputBegan(input: InputObject, isGameProcessed: boolean)
	if isGameProcessed or input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	if not thumbstickFinger and isOnThumbstick(input.Position) then
		thumbstickFinger = input
		return
	end

	table.insert(fingers, input)
	lastDistance = measurePinch()
end

local function onPinch()
	local distance = measurePinch()
	local previous = lastDistance
	lastDistance = distance
	if distance and previous and distance > 0 then
		-- Afastar os dedos aproxima
		ViewModelHands.zoom(previous / distance)
	end
end

local function onInputChanged(input: InputObject, isGameProcessed: boolean)
	if input.UserInputType == Enum.UserInputType.Touch then
		if table.find(fingers, input) then
			onPinch()
		end
		return
	end

	if isGameProcessed or input.UserInputType ~= Enum.UserInputType.MouseWheel then
		return
	end

	local scrolled = input.Position.Z
	if scrolled == 0 then
		return
	end

	local step = ViewModelConfig.ScopeZoom.WheelStep
	ViewModelHands.zoom(if scrolled > 0 then 1 / step else step)
end

local function onInputEnded(input: InputObject)
	if input == thumbstickFinger then
		thumbstickFinger = nil
		return
	end

	local index = table.find(fingers, input)
	if index then
		table.remove(fingers, index)
		lastDistance = measurePinch()
	end
end

UserInputService.InputBegan:Connect(onInputBegan)
UserInputService.InputChanged:Connect(onInputChanged)
UserInputService.InputEnded:Connect(onInputEnded)
