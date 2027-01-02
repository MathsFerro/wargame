--!strict
-- Valores do killfeed e o formato da entrada que o server envia aos clients.

local ConstructionConfig = require(script.Parent.ConstructionConfig)
local ThrowableConfig = require(script.Parent.ThrowableConfig)

export type Entry = {
	killerName: string,
	killerColor: Color3,
	isKillerBot: boolean,
	victimName: string,
	victimColor: Color3,
	isVictimBot: boolean,
	weaponId: string,
}

local KillFeedConfig = {
	Duration = 5, -- segundos na tela antes de sair
	MaxEntries = 5,
	-- As eliminações feitas por bots não aparecem. Com true, aparecem só as de jogadores
	ShowsPlayersKilledByBots = false,
	DisplayOrder = 20, -- acima da tela de loadout, para as eliminações continuarem visíveis
	-- Largura de cada nome, em pixels; o excesso vira reticências. Com 90, a linha não passa do
	-- centro em um celular de 568 px de largura
	MaxNameWidth = 90,
	-- Rótulo à parte ao lado do nome de um bot, para não ser cortado junto com ele
	BotTag = table.freeze({
		TextSize = 13,
		Color = Color3.fromRGB(190, 200, 215),
	}),
	NeutralColor = Color3.new(1, 1, 1), -- quem não tem time, inclusive bonecos
	ExitSpring = table.freeze({
		Frequency = 4,
		DampingRatio = 1, -- sem ultrapassar, para a linha não voltar
	}),
	-- Por identificador de arma. Sem IconId, a linha mostra o DisplayName daqui ou o do
	-- WeaponConfig
	Weapons = table.freeze({
		MP5 = table.freeze({
			IconId = "",
		}),
		Rifle = table.freeze({
			IconId = "",
		}),
		M870 = table.freeze({
			IconId = "",
		}),
		AK47 = table.freeze({
			IconId = "",
		}),
		M249 = table.freeze({
			IconId = "",
		}),
		AWM = table.freeze({
			IconId = "",
		}),
		Kar98k = table.freeze({
			IconId = "",
		}),
		M14 = table.freeze({
			IconId = "",
		}),
		P90 = table.freeze({
			IconId = "",
		}),
		FAMAS = table.freeze({
			IconId = "",
		}),
		AA12 = table.freeze({
			IconId = "",
		}),
		VSS = table.freeze({
			IconId = "",
		}),
		Minigun = table.freeze({
			IconId = "",
		}),
		Vector = table.freeze({
			IconId = "",
		}),
		Pistol = table.freeze({
			IconId = "",
		}),
		Glock18 = table.freeze({
			IconId = "",
		}),
		M1911 = table.freeze({
			IconId = "",
		}),
		MauserC96 = table.freeze({
			IconId = "",
		}),
		MK23 = table.freeze({
			IconId = "",
		}),
		Revolver = table.freeze({
			IconId = "",
		}),
		SawedOff = table.freeze({
			IconId = "",
		}),
		DesertEagle = table.freeze({
			IconId = "",
		}),
		Grenade = table.freeze({
			IconId = "",
			DisplayName = ThrowableConfig.Throwables.Grenade.DisplayName,
		}),
		BarbedWire = table.freeze({
			IconId = "",
			DisplayName = ConstructionConfig.Catalog.BarbedWire.DisplayName,
		}),
	}),
}

return table.freeze(KillFeedConfig)
