--!strict
-- Recebe do server os tiros aceitos. O client não envia nada por aqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local ShotEffects = require(script.Parent.ShotEffects)

local events = ReplicatedStorage:WaitForChild("Events")
local shotEffect = events:WaitForChild("ShotEffect") :: UnreliableRemoteEvent

local ShotEffectsServiceClient = {}

function ShotEffectsServiceClient.onShot(callback: (shot: ShotEffects.Shot) -> ())
	shotEffect.OnClientEvent:Connect(
		function(
			shooter: Player?,
			weaponNetId: number,
			origin: Vector3,
			endPoint: Vector3,
			surfaceNetId: number,
			normal: Vector3?
		)
			local weaponId = ShotEffectConfig.NetWeaponIds[weaponNetId]
			local surface = ShotEffectConfig.NetSurfaces[surfaceNetId]
			-- Quem atirou pode ter saído antes de o evento chegar
			if not shooter or not weaponId or not surface then
				return
			end

			callback({
				shooter = shooter,
				weaponId = weaponId,
				origin = origin,
				endPoint = endPoint,
				normal = normal or Vector3.zero,
				surface = surface,
			})
		end
	)
end

return table.freeze(ShotEffectsServiceClient)
