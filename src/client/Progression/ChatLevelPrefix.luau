--!strict
-- Nível antes do nome no chat. OnIncomingMessage aceita um só callback no client: outro ajuste
-- de mensagem precisa entrar aqui. https://create.roblox.com/docs/chat/examples/group-chat-tags

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)

-- O callback não pode pausar: só lê o que o server já publicou
local function addPrefix(message: TextChatMessage): TextChatMessageProperties?
	local source = message.TextSource
	local player = source and Players:GetPlayerByUserId(source.UserId)
	if not player then
		return nil
	end

	local level = player:GetAttribute(ProgressionConfig.Attributes.Level) :: number?
	if not level then
		return nil
	end

	local prefix = string.gsub(ProgressionConfig.ChatPrefix, "{level}", tostring(level))
	local properties = Instance.new("TextChatMessageProperties")
	-- O prefixo original já traz o nome com a cor
	properties.PrefixText = prefix .. message.PrefixText

	return properties
end

local ChatLevelPrefix = {}

function ChatLevelPrefix.apply()
	TextChatService.OnIncomingMessage = addPrefix
end

return table.freeze(ChatLevelPrefix)
