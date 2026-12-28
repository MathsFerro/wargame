--!strict
-- O que cada nuvem de fumaça tampa agora, lida dos objetos que o server replica. Só contam as
-- bolas opacas que são desenhadas (SmokeShapeModule), para nada sumir ou aparecer fora delas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SegmentModule = require(script.Parent.SegmentModule)
local SmokeConfig = require(script.Parent.Parent.SmokeConfig)
local SmokeShapeModule = require(script.Parent.SmokeShapeModule)

type Cloud = SmokeShapeModule.Cloud

local SmokeVolumeModule = {}

function SmokeVolumeModule.read(object: Instance): Cloud?
	local center = object:GetAttribute(SmokeConfig.PositionAttribute)
	local teamName = object:GetAttribute(SmokeConfig.TeamAttribute)
	local endsAt = object:GetAttribute(SmokeConfig.EndsAtAttribute)
	if
		typeof(center) ~= "Vector3"
		or typeof(teamName) ~= "string"
		or typeof(endsAt) ~= "number"
	then
		return nil
	end

	return { center = center, teamName = teamName, endsAt = endsAt }
end

local function findAll(): { Cloud }
	local folder = ReplicatedStorage:FindFirstChild(SmokeConfig.FolderName)
	if not folder then
		return {}
	end

	local clouds = {}
	for _, object in folder:GetChildren() do
		local cloud = SmokeVolumeModule.read(object)
		if cloud then
			table.insert(clouds, cloud)
		end
	end

	return clouds
end

local function isInside(cloud: Cloud, point: Vector3, margin: number, now: number): boolean
	-- As bolas só são calculadas para quem está perto
	if (point - cloud.center).Magnitude > SmokeShapeModule.reach + margin then
		return false
	end

	for _, ball in SmokeShapeModule.getBalls(cloud, now) do
		if ball.radius > 0 and (point - ball.center).Magnitude <= ball.radius + margin then
			return true
		end
	end

	return false
end

-- A nuvem em que o ponto está, contando a folga além da borda. Entre várias, a de centro mais
-- próximo
function SmokeVolumeModule.findContaining(point: Vector3, margin: number): Cloud?
	local now = Workspace:GetServerTimeNow()
	local nearest: Cloud? = nil
	local nearestDistance = math.huge
	for _, cloud in findAll() do
		local distance = (point - cloud.center).Magnitude
		if distance < nearestDistance and isInside(cloud, point, margin, now) then
			nearest = cloud
			nearestDistance = distance
		end
	end

	return nearest
end

local function isCrossed(cloud: Cloud, from: Vector3, to: Vector3, now: number): boolean
	if SegmentModule.distanceTo(cloud.center, from, to) > SmokeShapeModule.reach then
		return false
	end

	for _, ball in SmokeShapeModule.getBalls(cloud, now) do
		if ball.radius > 0 and SegmentModule.distanceTo(ball.center, from, to) <= ball.radius then
			return true
		end
	end

	return false
end

-- Há fumaça em algum trecho entre os dois pontos, inclusive nas pontas
function SmokeVolumeModule.isSegmentBlocked(from: Vector3, to: Vector3): boolean
	local now = Workspace:GetServerTimeNow()
	for _, cloud in findAll() do
		if isCrossed(cloud, from, to, now) then
			return true
		end
	end

	return false
end

return table.freeze(SmokeVolumeModule)
