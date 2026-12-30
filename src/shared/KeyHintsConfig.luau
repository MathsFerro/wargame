--!strict
-- Dicas de teclas no canto inferior direito, para quem joga com mouse e teclado. Medidas em pixels.

local CrouchConfig = require(script.Parent.CrouchConfig)
local LeanConfig = require(script.Parent.LeanConfig)
local LoadoutConfig = require(script.Parent.LoadoutConfig)
local MovementConfig = require(script.Parent.MovementConfig)
local ScoreboardConfig = require(script.Parent.ScoreboardConfig)
local SettingsConfig = require(script.Parent.SettingsConfig)
local ShopConfig = require(script.Parent.ShopConfig)

export type Line = {
	Text: string,
	RequiresAlive: boolean, -- a tecla não age com o jogador morto
}

-- Teclas exibidas com um nome diferente do KeyCode
local KEY_NAMES: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.LeftShift] = "Shift",
}

local function createLine(key: Enum.KeyCode, action: string, requiresAlive: boolean): Line
	local keyName = KEY_NAMES[key] or key.Name

	return table.freeze({ Text = `[{keyName}] {action}`, RequiresAlive = requiresAlive })
end

-- De cima para baixo, do texto mais curto para o mais longo
local LINES: { Line } = {
	createLine(ShopConfig.ToggleKey, "Shop", false),
	-- Uma linha para as duas teclas
	table.freeze({
		Text = `[{LeanConfig.LeftKey.Name}/{LeanConfig.RightKey.Name}] Lean`,
		RequiresAlive = true,
	}),
	createLine(LoadoutConfig.ToggleKey, "Loadout", false),
	createLine(SettingsConfig.Menu.ToggleKey, "Settings", false),
	createLine(MovementConfig.SprintKeys[1], "Sprint", true),
	createLine(ScoreboardConfig.ToggleKey, "Scoreboard", false),
}

-- Com o agachar desativado, a tecla não age e não é anunciada
if CrouchConfig.IsEnabled then
	table.insert(LINES, 2, createLine(CrouchConfig.Keys[1], "Crouch", true))
end

return table.freeze({
	Lines = table.freeze(LINES),

	Width = 160,
	LineHeight = 22,
	TextSize = 18,
	StrokeThickness = 1.5,
	MarginRight = 12,
	MarginBottom = 12,

	Font = SettingsConfig.Menu.Font,
	TextColor = SettingsConfig.Menu.TextColor,
	StrokeColor = SettingsConfig.Menu.BorderColor,
})
