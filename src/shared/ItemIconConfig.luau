--!strict
-- GERADO por tools/models/build.js icons: não edite à mão.
-- Miniaturas dos itens (ver docs/refs/3d/modelos-low-poly.md): a imagem publicada de cada uma e a
-- proporção dela (largura sobre altura). Os PNG de origem ficam em assets/images/icons/.

export type Icon = { Image: string, AspectRatio: number }

local ICONS: { [string]: Icon } = {
	["AA12"] = { Image = "rbxassetid://87683211778918", AspectRatio = 2.537 },
	["AK47"] = { Image = "rbxassetid://127660469183234", AspectRatio = 2.099 },
	["AWM"] = { Image = "rbxassetid://73449118975883", AspectRatio = 2.881 },
	["Binoculars"] = { Image = "rbxassetid://130772831770208", AspectRatio = 1.614 },
	["DesertEagle"] = { Image = "rbxassetid://114850965623327", AspectRatio = 1.346 },
	["DirtBox"] = { Image = "rbxassetid://138568871348082", AspectRatio = 1.277 },
	["FAMAS"] = { Image = "rbxassetid://133303904141425", AspectRatio = 2.198 },
	["Glock18"] = { Image = "rbxassetid://132029529883729", AspectRatio = 0.980 },
	["Grenade"] = { Image = "rbxassetid://104999515831300", AspectRatio = 0.836 },
	["Hammer"] = { Image = "rbxassetid://130581344891020", AspectRatio = 0.836 },
	["Kar98k"] = { Image = "rbxassetid://71200805232957", AspectRatio = 4.048 },
	["M14"] = { Image = "rbxassetid://135642577529317", AspectRatio = 3.723 },
	["M1911"] = { Image = "rbxassetid://116166633898337", AspectRatio = 1.356 },
	["M249"] = { Image = "rbxassetid://139426277206896", AspectRatio = 3.517 },
	["M870"] = { Image = "rbxassetid://76148045026574", AspectRatio = 4.080 },
	["MauserC96"] = { Image = "rbxassetid://113327076457035", AspectRatio = 1.409 },
	["MedKit"] = { Image = "rbxassetid://134706057072456", AspectRatio = 1.200 },
	["Minigun"] = { Image = "rbxassetid://95084026932562", AspectRatio = 2.227 },
	["MK23"] = { Image = "rbxassetid://81434574906052", AspectRatio = 1.777 },
	["MP5"] = { Image = "rbxassetid://108550088941834", AspectRatio = 1.828 },
	["P90"] = { Image = "rbxassetid://116460815907647", AspectRatio = 1.855 },
	["Pistol"] = { Image = "rbxassetid://113474175808583", AspectRatio = 1.342 },
	["Revolver"] = { Image = "rbxassetid://75470819778635", AspectRatio = 1.483 },
	["Rifle"] = { Image = "rbxassetid://107253410825237", AspectRatio = 1.992 },
	["SawedOff"] = { Image = "rbxassetid://138970630911380", AspectRatio = 1.917 },
	["ShieldBox"] = { Image = "rbxassetid://119077267907733", AspectRatio = 1.200 },
	["Shovel"] = { Image = "rbxassetid://71202891793821", AspectRatio = 1.010 },
	["Smoke"] = { Image = "rbxassetid://72316033413015", AspectRatio = 0.544 },
	["Vector"] = { Image = "rbxassetid://96383954122784", AspectRatio = 1.747 },
	["VSS"] = { Image = "rbxassetid://116282737989076", AspectRatio = 2.629 },
}

return table.freeze(ICONS)
