--!strict
-- Zahlen kurz und lesbar machen: 1234 -> "1.23K", 5600000 -> "5.6M".

local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

local function trimZeros(text: string): string
	if string.find(text, "%.") then
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
	end
	return text
end

-- Kurzform mit Suffix. Unter 1000 ohne Nachkommastellen.
function Format.short(value: number): string
	if value ~= value then
		return "0" -- NaN
	end
	local negative = value < 0
	local n = math.abs(value)
	local tier = 1
	while n >= 1000 and tier < #SUFFIXES do
		n /= 1000
		tier += 1
	end

	local text: string
	if tier == 1 then
		text = tostring(math.floor(n))
	else
		-- Abschneiden statt Runden, damit 999.999K nicht als "1000K" erscheint
		local decimals = if n < 10 then 2 elseif n < 100 then 1 else 0
		local factor = 10 ^ decimals
		local truncated = math.floor(n * factor) / factor
		text = trimZeros(string.format(`%.{decimals}f`, truncated)) .. SUFFIXES[tier]
	end

	return if negative then "-" .. text else text
end

-- Geldbetrag mit Währungszeichen.
function Format.cash(value: number): string
	return "$" .. Format.short(value)
end

-- Einkommen pro Sekunde.
function Format.perSecond(value: number): string
	return "$" .. Format.short(value) .. "/s"
end

-- Sekunden als m:ss.
function Format.duration(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

return table.freeze(Format)
