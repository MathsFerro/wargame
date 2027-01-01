--!strict
-- Anima os corpos dos bots: cria a animação de cada um que chega e a solta quando ele sai.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BotAnimation = require(script.Parent.BotAnimation)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)

local UPDATE_INTERVAL = BotNavigationConfig.Animation.UpdateInterval

type Watched = { animation: BotAnimation.BotAnimation? }

-- Pelo personagem: cada vida de um bot tem um novo
local watchedBots: { [Instance]: Watched } = {}
local elapsed = 0

local function watch(character: Instance)
	if watchedBots[character] then
		return
	end

	local watched: Watched = {}
	watchedBots[character] = watched
	local animation = BotAnimation.new(character :: Model)
	-- O corpo pode ter sido retirado durante a espera
	if animation and watchedBots[character] ~= watched then
		animation:Destroy()
		return
	end
	watched.animation = animation
end

local function unwatch(character: Instance)
	local watched = watchedBots[character]
	if not watched then
		return
	end

	watchedBots[character] = nil
	if watched.animation then
		watched.animation:Destroy()
	end
end

local function update(deltaTime: number)
	elapsed += deltaTime
	if elapsed < UPDATE_INTERVAL then
		return
	end

	elapsed = 0
	for _, watched in watchedBots do
		if watched.animation then
			watched.animation:update()
		end
	end
end

CollectionService:GetInstanceAddedSignal(BotConfig.CharacterTag):Connect(watch)
CollectionService:GetInstanceRemovedSignal(BotConfig.CharacterTag):Connect(unwatch)
for _, character in CollectionService:GetTagged(BotConfig.CharacterTag) do
	task.spawn(watch, character)
end

RunService.Heartbeat:Connect(update)
