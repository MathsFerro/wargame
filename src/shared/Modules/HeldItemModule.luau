--!strict
-- O que o personagem tem na mão. Cada item é uma Tool; nas armas, o nome é o Id do catálogo.

local HeldPoseConfig = require(script.Parent.Parent.HeldPoseConfig)
local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

local HeldItemModule = {}

-- Retorna nil com as mãos vazias ou com uma ferramenta que não é arma
function HeldItemModule.findWeapon(character: Instance): WeaponConfig.Weapon?
	local tool = character:FindFirstChildWhichIsA("Tool")
	if not tool then
		return nil
	end

	return WeaponConfig.Weapons[tool.Name]
end

local function findHandle(tool: Tool): BasePart?
	local handle = tool:FindFirstChild("Handle")

	return if handle and handle:IsA("BasePart") then handle else nil
end

-- A Tool continua na mão, mas o item sumiu (bloco sem estoque)
function HeldItemModule.isHoldingHiddenItem(character: Instance): boolean
	local tool = character:FindFirstChildWhichIsA("Tool")
	local handle = if tool then findHandle(tool) else nil

	return handle ~= nil and handle.Transparency >= 1
end

-- Retorna nil com as mãos vazias ou com o item sumido
function HeldItemModule.findPose(character: Instance): HeldPoseConfig.Pose?
	local tool = character:FindFirstChildWhichIsA("Tool")
	local handle = if tool then findHandle(tool) else nil
	if not tool or not handle or handle.Transparency >= 1 then
		return nil
	end

	return HeldPoseConfig.Poses[tool.Name]
end

return table.freeze(HeldItemModule)
