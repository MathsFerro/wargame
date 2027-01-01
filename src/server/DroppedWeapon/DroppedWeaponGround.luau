--!strict
-- As armas que estão no chão: assentar, cair de novo sem apoio, expirar e respeitar o teto. O
-- pente fica só aqui, e o client recebe apenas um objeto invisível com os atributos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

export type Drop = {
	read part: BasePart,
	read weaponId: string,
	read ammo: number,
	forward: Vector3, -- horizontal
	position: Vector3, -- no apoio
	supportConnection: RBXScriptConnection?,
	isFromBot: boolean?,
}

local drops: { [Instance]: Drop } = {}
local oldestFirst: { Drop } = {}
local pool: ObjectPoolModule.ObjectPool<BasePart>
local folder: Folder
local lastSerial = 0
local random = Random.new()

local DroppedWeaponGround = {}

-- Fora dos raios e sem colisão, para não parar tiros nem atrapalhar construção e caixas
local function createMarker(): BasePart
	local part = Instance.new("Part")
	part.Name = DroppedWeaponConfig.Tag
	part.Size = DroppedWeaponConfig.MarkerSize
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part:AddTag(DroppedWeaponConfig.Tag)

	return part
end

local function findSupport(point: Vector3, forward: Vector3): (Vector3?, BasePart?)
	return SceneryModule.findSupport(
		point,
		forward,
		DroppedWeaponConfig.Footprint,
		DroppedWeaponConfig.MaxFallDistance
	)
end

-- Retira do chão sem devolver o objeto ao pool. nil se não é uma arma no chão
function DroppedWeaponGround.take(part: Instance): Drop?
	local drop = drops[part]
	if not drop then
		return nil
	end

	drops[part] = nil
	table.remove(oldestFirst, table.find(oldestFirst, drop))
	if drop.supportConnection then
		drop.supportConnection:Disconnect()
		drop.supportConnection = nil
	end

	return drop
end

-- Uma vez para cada take
function DroppedWeaponGround.recycle(drop: Drop)
	pool:Release(drop.part)
end

local function remove(part: Instance)
	local drop = DroppedWeaponGround.take(part)
	if drop then
		DroppedWeaponGround.recycle(drop)
	end
end

local rest: (drop: Drop, position: Vector3, support: BasePart, fromHeight: number) -> ()

-- O apoio foi destruído: cai até o próximo, sem reiniciar o tempo
local function fall(drop: Drop)
	if drops[drop.part] ~= drop then
		return
	end

	local point = drop.position + Vector3.yAxis * DroppedWeaponConfig.ResettleLift
	local position, support = findSupport(point, drop.forward)
	if not position or not support then
		remove(drop.part)
		return
	end

	rest(drop, position, support, drop.position.Y)
end

-- fromHeight é só para o client animar a queda até position
function rest(drop: Drop, position: Vector3, support: BasePart, fromHeight: number)
	if drop.supportConnection then
		drop.supportConnection:Disconnect()
	end

	drop.position = position
	drop.part.CFrame = CFrame.lookAlong(position, drop.forward)
	drop.part:SetAttribute(DroppedWeaponConfig.FallHeightAttribute, fromHeight)
	drop.part:SetAttribute(DroppedWeaponConfig.FallStartedAtAttribute, Workspace:GetServerTimeNow())
	-- Por último: é a mudança dele que avisa o client de uma queda nova
	drop.part:SetAttribute(DroppedWeaponConfig.PositionAttribute, position)
	drop.supportConnection = support.Destroying:Once(function()
		-- Adiado, para o apoio destruído já ter saído do mundo
		task.defer(fall, drop)
	end)
end

-- Larga uma arma a partir de point, virada para um lado sorteado. Sem apoio embaixo, ela não
-- chega a existir
function DroppedWeaponGround.add(weaponId: string, ammo: number, point: Vector3): Drop?
	local forward = CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0).LookVector
	local position, support = findSupport(point, forward)
	if not position or not support then
		return nil
	end

	local part = pool:Acquire()
	local drop: Drop = {
		part = part,
		weaponId = weaponId,
		ammo = ammo,
		forward = forward,
		position = position,
	}
	drops[part] = drop
	table.insert(oldestFirst, drop)

	lastSerial += 1
	part:SetAttribute(DroppedWeaponConfig.SerialAttribute, lastSerial)
	part:SetAttribute(DroppedWeaponConfig.WeaponAttribute, weaponId)
	part:SetAttribute(
		DroppedWeaponConfig.ExpiresAtAttribute,
		Workspace:GetServerTimeNow() + DroppedWeaponConfig.Lifetime
	)
	-- A queda é desenhada de perto do apoio, e não de onde o dono estava, para a arma surgir logo
	rest(drop, position, support, position.Y + DroppedWeaponConfig.Fall.StartHeight)
	part.Parent = folder

	-- A comparação ignora o prazo de uma arma que já saiu do chão
	task.delay(DroppedWeaponConfig.Lifetime, function()
		if drops[part] == drop then
			remove(part)
		end
	end)

	if #oldestFirst > DroppedWeaponConfig.MaxDrops then
		remove(oldestFirst[1].part)
	end

	return drop
end

-- Abre lugar para mais uma arma de bot, no limite delas ou no de todas. Retorna se há lugar: com o chão
-- cheio só de armas de jogadores, não há
local function makeRoomForBotDrop(): boolean
	local botDrops: { Drop } = {}
	for _, drop in oldestFirst do
		if drop.isFromBot then
			table.insert(botDrops, drop)
		end
	end

	local isFull = #botDrops >= DroppedWeaponConfig.MaxBotDrops
		or #oldestFirst >= DroppedWeaponConfig.MaxDrops
	if not isFull then
		return true
	end

	local oldest = botDrops[1]
	if not oldest then
		return false
	end
	remove(oldest.part)

	return true
end

-- Como o add, com um limite próprio: as mortes dos bots não tiram do chão as armas dos jogadores.
-- Por isso a sobra sai antes, senão o add tiraria a mais antiga de todas
function DroppedWeaponGround.addFromBot(weaponId: string, ammo: number, point: Vector3)
	if not makeRoomForBotDrop() then
		return
	end

	local drop = DroppedWeaponGround.add(weaponId, ammo, point)
	if drop then
		drop.isFromBot = true
	end
end

-- nil se o objeto não é uma arma no chão
function DroppedWeaponGround.find(part: Instance): Drop?
	return drops[part]
end

-- Tira do chão uma arma largada antes. Compara o Drop, e não o objeto, que o pool pode já ter
-- dado a outra arma
function DroppedWeaponGround.removeDrop(drop: Drop)
	if drops[drop.part] == drop then
		remove(drop.part)
	end
end

function DroppedWeaponGround.clear()
	while oldestFirst[1] do
		remove(oldestFirst[1].part)
	end
end

function DroppedWeaponGround.init()
	folder = Instance.new("Folder")
	folder.Name = DroppedWeaponConfig.FolderName
	folder.Parent = Workspace

	pool = ObjectPoolModule.new({
		Create = createMarker,
		OnAcquire = function(_part: BasePart) end, -- entra no mapa só depois de configurado
		OnRelease = function(part: BasePart)
			part.Parent = nil
		end,
		InitialSize = DroppedWeaponConfig.MaxDrops,
	})
end

return table.freeze(DroppedWeaponGround)
