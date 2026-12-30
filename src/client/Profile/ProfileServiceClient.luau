--!strict
-- Pede ao server o Profile do próprio jogador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local getProfile = events:WaitForChild("GetProfile") :: RemoteFunction

local ProfileServiceClient = {}

-- Pausa a thread até o server responder. nil se não houver dados
function ProfileServiceClient.load(): ProfileConfig.Profile?
	local isOk, result = pcall(function()
		return getProfile:InvokeServer()
	end)

	if not isOk or not result.Success then
		warn(`[Profile] falha ao carregar: {if isOk then result.Message else result}`)
		return nil
	end

	return result.Profile
end

return table.freeze(ProfileServiceClient)
