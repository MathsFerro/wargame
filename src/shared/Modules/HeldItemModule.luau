--!strict
-- Qual arma do catálogo o personagem tem na mão. Cada arma é uma Tool com o Id dela no nome.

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

return table.freeze(HeldItemModule)
