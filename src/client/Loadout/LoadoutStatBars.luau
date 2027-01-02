--!strict
-- Atributos de uma arma, com o valor do catálogo e uma barra: mais cheia é melhor. Com uma arma de
-- referência (a equipada), cada barra é comparada com a dela, pela fração da barra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen.StatBars

export type Options = {
	rowHeight: number,
	barHeight: number,
}

type Row = { stat: LoadoutConfig.Stat, value: TextLabel, bar: TileElements.CompareBar }

type State = { _rows: { Row } }

local LoadoutStatBars = {}
LoadoutStatBars.__index = LoadoutStatBars

export type LoadoutStatBars = typeof(setmetatable({} :: State, LoadoutStatBars))

local function createRowFrame(index: number, rowHeight: number, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromOffset(0, (index - 1) * rowHeight)
	frame.Size = UDim2.new(1, 0, 0, rowHeight)
	frame.BackgroundTransparency = 1
	frame.Parent = parent

	return frame
end

local function createRow(stat: LoadoutConfig.Stat, barHeight: number, frame: Frame): Row
	frame.Name = stat.Attribute
	LoadoutElements.createText({
		text = stat.Label,
		textSize = config.TextSize,
		position = UDim2.new(),
		size = UDim2.new(0, config.LabelWidth, 1, 0),
		color = ui.MutedTextColor,
	}, frame)

	local bar = TileElements.createCompareBar(frame)
	bar.track.AnchorPoint = Vector2.new(0, 0.5)
	bar.track.Position = UDim2.new(0, config.LabelWidth, 0.5, 0)
	bar.track.Size =
		UDim2.new(1, -(config.LabelWidth + config.ValueWidth + config.Gap), 0, barHeight)

	local value = LoadoutElements.createText({
		textSize = config.TextSize,
		position = UDim2.new(1, -config.ValueWidth, 0, 0),
		size = UDim2.new(0, config.ValueWidth, 1, 0),
	}, frame)
	value.TextXAlignment = Enum.TextXAlignment.Right

	return { stat = stat, value = value, bar = bar }
end

-- Com vários projéteis, o dano é o do tiro inteiro; na recarga por bala, o tempo é o do pente todo;
-- na rajada, a cadência conta a pausa
local function findValue(weapon: WeaponConfig.Weapon, attribute: string): number?
	local value: number? = (weapon :: any)[attribute]
	if not value then
		return nil
	end

	if attribute == "BodyDamage" and weapon.Pellets then
		return value * weapon.Pellets.Count
	end
	if attribute == "ReloadDuration" and weapon.ReloadsPerShell then
		return value * weapon.MagazineSize
	end
	if attribute == "FireRate" and weapon.Burst then
		return weapon.Burst.Count * weapon.Burst.Rate
	end

	return value
end

-- Fração da barra do atributo; nil se a arma não o tem
local function findRatio(weapon: WeaponConfig.Weapon?, stat: LoadoutConfig.Stat): number?
	local value = if weapon then findValue(weapon, stat.Attribute) else nil
	if not value then
		return nil
	end

	return math.clamp((value - stat.Empty) / (stat.Full - stat.Empty), 0, 1)
end

local function showRow(row: Row, weapon: WeaponConfig.Weapon, reference: WeaponConfig.Weapon?)
	local stat = row.stat
	local value = findValue(weapon, stat.Attribute)
	local ratio = findRatio(weapon, stat)
	if not value or not ratio then
		row.value.Text = config.MissingValue
		TileElements.setCompareBar(row.bar, 0, nil)
		return
	end

	-- Uma casa decimal: o valor exato do dano não cabe bem ao lado da barra
	row.value.Text = `{math.floor(value * 10 + 0.5) / 10}{stat.Unit}`
	TileElements.setCompareBar(row.bar, ratio, findRatio(reference, stat))
end

-- As linhas ficam empilhadas a partir do alto do pai, na largura dele
function LoadoutStatBars.new(options: Options, parent: Instance): LoadoutStatBars
	local rows = {}
	for index, stat in LoadoutConfig.Stats do
		local frame = createRowFrame(index, options.rowHeight, parent)
		rows[index] = createRow(stat, options.barHeight, frame)
	end

	return setmetatable({ _rows = rows }, LoadoutStatBars)
end

-- Sem reference, as barras ficam amarelas e sem o traço
function LoadoutStatBars.show(
	self: LoadoutStatBars,
	weapon: WeaponConfig.Weapon,
	reference: WeaponConfig.Weapon?
)
	for _, row in self._rows do
		showRow(row, weapon, reference)
	end
end

return LoadoutStatBars
