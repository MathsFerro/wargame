--!strict
-- Recebe do server os tiros aceitos. O client não envia nada por aqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local ShotEffects = require(script.Parent.ShotEffects)

local events = ReplicatedStorage:WaitForChild("Events")
local shotEffect = events:WaitForChild("ShotEffect") :: UnreliableRemoteEvent

local ShotEffectsServiceClient = {}

function ShotEffectsServiceClient.onShot(callback: (shot: ShotEffects.Shot) -> ())
	shotEffect.OnClientEvent:Connect(
		function(
			shooter: ParticipantModule.Participant?,
			weaponNetId: number,
			origin: Vector3,
			endPoints: { Vector3 },
			surfaceNetIds: { number },
			normals: { Vector3 }
		)
			local weaponId = ShotEffectConfig.NetWeaponIds[weaponNetId]
			-- Quem atirou pode ter saído antes de o evento chegar
			if not shooter or not weaponId then
				return
			end

			local impacts: { ShotEffectConfig.ShotImpact } = {}
			for index, endPoint in endPoints do
				local surface = ShotEffectConfig.NetSurfaces[surfaceNetIds[index]]
				if surface then
					table.insert(
						impacts,
						{ EndPoint = endPoint, Normal = normals[index], Surface = surface }
					)
				end
			end

			callback({ shooter = shooter, weaponId = weaponId, origin = origin, impacts = impacts })
		end
	)
end

return table.freeze(ShotEffectsServiceClient)
