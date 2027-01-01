--!strict
-- Versões no formato X.Y.Z, comparadas por número: 1.0.10 é maior que 1.0.9.

local VersionModule = {}

local function parse(version: string): { number }?
	local major, minor, patch = string.match(version, "^(%d+)%.(%d+)%.(%d+)$")
	if not major or not minor or not patch then
		return nil
	end

	return { tonumber(major) :: number, tonumber(minor) :: number, tonumber(patch) :: number }
end

function VersionModule.isValid(version: string): boolean
	return parse(version) ~= nil
end

-- Uma versão inválida nunca é mais nova, e qualquer versão válida é mais nova que uma inválida
function VersionModule.isNewer(version: string, reference: string): boolean
	local numbers = parse(version)
	if not numbers then
		return false
	end

	local referenceNumbers = parse(reference)
	if not referenceNumbers then
		return true
	end

	for index, number in numbers do
		if number ~= referenceNumbers[index] then
			return number > referenceNumbers[index]
		end
	end

	return false
end

return table.freeze(VersionModule)
