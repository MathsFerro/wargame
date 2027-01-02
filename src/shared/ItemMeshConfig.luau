--!strict
-- GERADO por tools/models/build.js export: não edite à mão.
-- Malhas low poly dos itens (ver docs/refs/3d/modelos-low-poly.md). A chave é "<Item>/<Peça>", a
-- mesma da MeshPart em ReplicatedStorage.Models.Items.<Item>.<Peça>. Size e Center são a caixa da
-- malha a partir da origem do item (a empunhadura), em studs; Color é a cor que mais aparece,
-- usada no bloco que entra no lugar quando a malha não está no place.

export type Piece = { Size: Vector3, Center: Vector3, Color: Color3, MeshId: string }

local PIECES: { [string]: Piece } = {
	["AA12/Body"] = { Size = Vector3.new(0.27, 0.91, 2.59), Center = Vector3.new(0, -0.025, -0.355), Color = Color3.fromRGB(65, 82, 80), MeshId = "rbxassetid://117662578995366" },
	["AK47/Body"] = { Size = Vector3.new(0.34, 1.18, 2.93), Center = Vector3.new(0, -0.26, -0.435), Color = Color3.fromRGB(130, 97, 49), MeshId = "rbxassetid://103349650509315" },
	["AWM/Body"] = { Size = Vector3.new(0.321, 0.92, 2.96), Center = Vector3.new(0.047, 0.06, -0.48), Color = Color3.fromRGB(89, 109, 70), MeshId = "rbxassetid://140650657149864" },
	["AWM/ScopeEyepiece"] = { Size = Vector3.new(0.176, 0.176, 0.16), Center = Vector3.new(0, 0.4, 0.2), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://131661660773940" },
	["Binoculars/Body"] = { Size = Vector3.new(0.993, 0.453, 1.045), Center = Vector3.new(0, 0, -0.038), Color = Color3.fromRGB(65, 83, 52), MeshId = "rbxassetid://118578987440468" },
	["DesertEagle/Slide"] = { Size = Vector3.new(0.316, 0.29, 0.55), Center = Vector3.new(0, 0.195, 0.095), Color = Color3.fromRGB(163, 190, 172), MeshId = "rbxassetid://128721170370875" },
	["DesertEagle/Body"] = { Size = Vector3.new(0.28, 0.96, 1.395), Center = Vector3.new(0, -0.12, -0.228), Color = Color3.fromRGB(104, 123, 116), MeshId = "rbxassetid://111092324072841" },
	["DirtBox/Body"] = { Size = Vector3.new(1.6, 0.84, 1.08), Center = Vector3.new(0, 0.42, 0), Color = Color3.fromRGB(122, 107, 69), MeshId = "rbxassetid://83581159906572" },
	["FAMAS/Body"] = { Size = Vector3.new(0.25, 0.97, 2.3), Center = Vector3.new(0, 0.035, 0.02), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://101390789374392" },
	["Glock18/Slide"] = { Size = Vector3.new(0.256, 0.22, 1.015), Center = Vector3.new(0, 0.16, -0.207), Color = Color3.fromRGB(65, 82, 80), MeshId = "rbxassetid://112265128254607" },
	["Glock18/Body"] = { Size = Vector3.new(0.228, 0.85, 1.01), Center = Vector3.new(0, -0.355, -0.165), Color = Color3.fromRGB(30, 36, 36), MeshId = "rbxassetid://72567336883005" },
	["Grenade/Body"] = { Size = Vector3.new(0.669, 0.9, 0.754), Center = Vector3.new(0, 0.1, -0.043), Color = Color3.fromRGB(89, 109, 70), MeshId = "rbxassetid://137174622724675" },
	["Hammer/Body"] = { Size = Vector3.new(0.4, 1.55, 0.85), Center = Vector3.new(0, 0.125, 0), Color = Color3.fromRGB(104, 123, 116), MeshId = "rbxassetid://94087918750788" },
	["Kar98k/Body"] = { Size = Vector3.new(0.22, 0.61, 3.05), Center = Vector3.new(0, 0.005, -0.525), Color = Color3.fromRGB(101, 78, 41), MeshId = "rbxassetid://125098978987624" },
	["Kar98k/Bolt"] = { Size = Vector3.new(0.236, 0.19, 0.41), Center = Vector3.new(0.061, 0.132, 0.205), Color = Color3.fromRGB(104, 123, 116), MeshId = "rbxassetid://96871906360085" },
	["Kar98k/BoltKnob"] = { Size = Vector3.new(0.08, 0.074, 0.074), Center = Vector3.new(0.164, 0.055, 0.13), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://94476447764540" },
	["M14/Body"] = { Size = Vector3.new(0.22, 0.695, 3.065), Center = Vector3.new(0, -0.043, -0.537), Color = Color3.fromRGB(130, 97, 49), MeshId = "rbxassetid://101802127001850" },
	["M1911/Slide"] = { Size = Vector3.new(0.206, 0.2, 1.035), Center = Vector3.new(0, 0.16, -0.227), Color = Color3.fromRGB(104, 123, 116), MeshId = "rbxassetid://102087205832444" },
	["M1911/Body"] = { Size = Vector3.new(0.2, 0.82, 1.12), Center = Vector3.new(0, -0.15, -0.14), Color = Color3.fromRGB(86, 103, 99), MeshId = "rbxassetid://85339333393111" },
	["M249/Body"] = { Size = Vector3.new(0.36, 0.81, 3.36), Center = Vector3.new(0, -0.055, -0.62), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://134036061324390" },
	["M870/Body"] = { Size = Vector3.new(0.27, 0.62, 3.04), Center = Vector3.new(0, 0.01, -0.48), Color = Color3.fromRGB(65, 82, 80), MeshId = "rbxassetid://76118857265593" },
	["M870/Pump"] = { Size = Vector3.new(0.262, 0.2, 0.44), Center = Vector3.new(0, 0.02, -1), Color = Color3.fromRGB(130, 97, 49), MeshId = "rbxassetid://129653314657938" },
	["MauserC96/Body"] = { Size = Vector3.new(0.192, 0.947, 1.37), Center = Vector3.new(0, -0.153, -0.265), Color = Color3.fromRGB(86, 103, 99), MeshId = "rbxassetid://71097883325013" },
	["MauserC96/Bolt"] = { Size = Vector3.new(0.16, 0.08, 0.34), Center = Vector3.new(0, 0.22, 0.11), Color = Color3.fromRGB(86, 103, 99), MeshId = "rbxassetid://121174392160154" },
	["MauserC96/Clip"] = { Size = Vector3.new(0.07, 0.2, 0.16), Center = Vector3.new(0, -0.02, -0.3), Color = Color3.fromRGB(171, 145, 74), MeshId = "rbxassetid://133085658965362" },
	["MedKit/Body"] = { Size = Vector3.new(1.6, 0.84, 1.08), Center = Vector3.new(0, 0.42, 0), Color = Color3.fromRGB(89, 109, 70), MeshId = "rbxassetid://112171067106346" },
	["Minigun/Body"] = { Size = Vector3.new(0.45, 1.08, 1.38), Center = Vector3.new(0, 0.02, -0.15), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://90279901299026" },
	["Minigun/Barrels"] = { Size = Vector3.new(0.425, 0.425, 1.25), Center = Vector3.new(0, 0.12, -1.425), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://139484360188446" },
	["MK23/Slide"] = { Size = Vector3.new(0.276, 0.27, 0.94), Center = Vector3.new(0, 0.175, -0.13), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://82479020503409" },
	["MK23/Body"] = { Size = Vector3.new(0.305, 0.912, 1.76), Center = Vector3.new(0, -0.134, -0.48), Color = Color3.fromRGB(65, 82, 80), MeshId = "rbxassetid://79489368567265" },
	["MP5/Body"] = { Size = Vector3.new(0.27, 1.03, 1.98), Center = Vector3.new(0, -0.15, -0.15), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://88083498472680" },
	["P90/Body"] = { Size = Vector3.new(0.234, 0.876, 1.735), Center = Vector3.new(0, 0.078, 0.243), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://97831034474971" },
	["Pistol/Body"] = { Size = Vector3.new(0.276, 0.853, 1.185), Center = Vector3.new(0, -0.113, -0.152), Color = Color3.fromRGB(89, 107, 103), MeshId = "rbxassetid://94704840531603" },
	["Revolver/Body"] = { Size = Vector3.new(0.184, 0.87, 1.325), Center = Vector3.new(0, -0.065, -0.243), Color = Color3.fromRGB(163, 190, 172), MeshId = "rbxassetid://73861554633017" },
	["Revolver/Cylinder"] = { Size = Vector3.new(0.38, 0.329, 0.31), Center = Vector3.new(0, 0.15, -0.11), Color = Color3.fromRGB(104, 123, 116), MeshId = "rbxassetid://72769394489403" },
	["Rifle/Body"] = { Size = Vector3.new(0.29, 1.165, 2.9), Center = Vector3.new(0, -0.182, -0.42), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://95888626325382" },
	["SawedOff/Body"] = { Size = Vector3.new(0.278, 0.77, 0.66), Center = Vector3.new(0, -0.035, 0.13), Color = Color3.fromRGB(65, 82, 80), MeshId = "rbxassetid://133338408454581" },
	["SawedOff/Barrels"] = { Size = Vector3.new(0.302, 0.285, 0.92), Center = Vector3.new(0, 0.103, -0.64), Color = Color3.fromRGB(104, 123, 116), MeshId = "rbxassetid://127416962543070" },
	["ShieldBox/Body"] = { Size = Vector3.new(1.6, 0.84, 1.08), Center = Vector3.new(0, 0.42, 0), Color = Color3.fromRGB(47, 99, 140), MeshId = "rbxassetid://96210894825424" },
	["Shovel/Body"] = { Size = Vector3.new(0.9, 3.65, 0.25), Center = Vector3.new(0, 0.525, 0), Color = Color3.fromRGB(163, 190, 172), MeshId = "rbxassetid://133105135089879" },
	["Smoke/Body"] = { Size = Vector3.new(0.48, 1.075, 0.572), Center = Vector3.new(0, 0.113, -0.044), Color = Color3.fromRGB(163, 190, 172), MeshId = "rbxassetid://99615855518304" },
	["Vector/Body"] = { Size = Vector3.new(0.21, 0.984, 1.79), Center = Vector3.new(0, -0.098, 0.145), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://79384112958673" },
	["VSS/Body"] = { Size = Vector3.new(0.228, 0.875, 2.565), Center = Vector3.new(0, 0.068, -0.262), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://125769703166698" },
	["VSS/ScopeEyepiece"] = { Size = Vector3.new(0.157, 0.157, 0.26), Center = Vector3.new(0, 0.4, 0.24), Color = Color3.fromRGB(39, 48, 47), MeshId = "rbxassetid://110980240351036" },
}

return table.freeze(PIECES)
