--!strict
-- Giro dos canos: o client só pede, e o server conta o progresso que libera o tiro. Só gira com o
-- jogador vivo, a arma na mão, sem recarga e fora de escada. O pedido fica guardado porque pode chegar antes da Tool,
-- que é o client quem saca.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldItemWatcherModule = require(script.Parent.Parent.Modules.HeldItemWatcherModule)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LadderService = require(script.Parent.Parent.Ladder.LadderService)
local SpinModule = require(ReplicatedStorage.Shared.Modules.SpinModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.WeaponService)

export type Response = { Success: boolean, Message: string }

type Spinner = {
	character: Model,
	isRequested: boolean,
	spin: WeaponConfig.Spin?, -- o da arma na mão; nil se ela não gira
	state: SpinModule.State,
	publishedAt: number,
	pendingPublish: thread?,
}

-- Só quem está vivo
local spinners: { [Player]: Spinner } = {}

local WeaponSpinService = {}

-- O atributo é só para os outros desenharem e ouvirem o giro. O intervalo impede que um client
-- modificado, alternando sem parar, encha todos de avisos
local function publish(spinner: Spinner)
	if spinner.pendingPublish then
		return
	end
	local isPublished = spinner.character:GetAttribute(WeaponConfig.SpinningAttribute) == true
	if isPublished == spinner.state.isOn then
		return
	end

	local now = os.clock()
	local remaining = spinner.publishedAt + WeaponConfig.Server.MinSpinPublishInterval - now
	if remaining > 0 then
		spinner.pendingPublish = task.delay(remaining, function()
			spinner.pendingPublish = nil
			publish(spinner)
		end)
		return
	end

	spinner.publishedAt = now
	spinner.character:SetAttribute(WeaponConfig.SpinningAttribute, spinner.state.isOn)
end

local function refresh(spinner: Spinner)
	local spin = spinner.spin
	if spin and spinner.state.isOn ~= spinner.isRequested then
		spinner.state = SpinModule.setOn(spin, spinner.state, spinner.isRequested, os.clock())
	end
	publish(spinner)
end

local function createSpinner(character: Model): Spinner
	return {
		character = character,
		isRequested = false,
		spin = nil,
		state = SpinModule.STOPPED,
		publishedAt = 0,
		pendingPublish = nil,
	}
end

-- Toda troca de item, inclusive por outra arma igual, recomeça com os canos parados
local function onHeldItemChanged(player: Player, character: Model)
	local spinner = spinners[player] or createSpinner(character)
	spinners[player] = spinner

	local weapon = WeaponService.findUsableWeapon(character)
	spinner.spin = if weapon then weapon.Spin else nil
	spinner.state = SpinModule.STOPPED
	refresh(spinner)
end

local function onLifeEnded(player: Player)
	local spinner = spinners[player]
	if not spinner then
		return
	end

	spinners[player] = nil
	if spinner.pendingPublish then
		task.cancel(spinner.pendingPublish)
	end
	spinner.character:SetAttribute(WeaponConfig.SpinningAttribute, false)
end

-- Na recarga e na escada. O client desliga e pede de novo depois
local function stopSpin(player: Player)
	local spinner = spinners[player]
	if spinner then
		spinner.isRequested = false
		refresh(spinner)
	end
end

-- isSpinning já chega como booleano, validado pelo controller
function WeaponSpinService.setSpinning(player: Player, isSpinning: boolean): Response
	local spinner = spinners[player]
	if not spinner then
		return { Success = false, Message = "You can't spin right now" }
	end
	if spinner.isRequested == isSpinning then
		return { Success = true, Message = "Nothing changed" }
	end
	if isSpinning and spinner.character:GetAttribute(LadderConfig.CharacterAttribute) then
		return { Success = false, Message = "You can't spin on a ladder" }
	end
	-- Só a recarga da arma que gira: a de outra é cancelada pela troca que ainda vai chegar.
	-- Desligar nunca é descartado
	if isSpinning and spinner.spin and WeaponService.isReloading(player) then
		return { Success = false, Message = "Reloading" }
	end

	spinner.isRequested = isSpinning
	refresh(spinner)

	return { Success = true, Message = if isSpinning then "Spinning" else "Stopped spinning" }
end

local function isReady(player: Player): boolean
	local spinner = spinners[player]
	local spin = if spinner then spinner.spin else nil
	if not spin then
		return false
	end

	local minimum = 1 - WeaponConfig.Server.SpinTolerance / spin.UpDuration

	return SpinModule.getProgress(spin, spinner.state, os.clock()) >= minimum
end

function WeaponSpinService.init()
	WeaponService.setSpinQuery(isReady)
	WeaponService.observeReloadStart(stopSpin)
	LadderService.observeEnter(stopSpin)
	HeldItemWatcherModule.observe({ onChanged = onHeldItemChanged, onEnded = onLifeEnded })
end

return table.freeze(WeaponSpinService)
