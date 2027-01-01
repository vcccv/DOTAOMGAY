function GetHeroName takes unit u returns string
	if u == null then
		return GetObjectName('n09T')
	endif
	return GetObjectName(HeroListTypeId[GetUnitPointValue(u)])
endfunction
function GetHeroNameByIndex takes integer i returns string
	if i == 0 then
		return GetObjectName('n09T')
	endif
	return GetObjectName(HeroListTypeId[i])
endfunction

function GetHeroIconFilePath takes unit u returns string
	if u == null then
		return "UI\\Widgets\\Console\\Undead\\undead-inventory-slotfiller.blp"
	endif
	return HerosIconFilePath[LoadInteger(HY, GetPlayerId(GetOwningPlayer(u)),'hHid')]
endfunction

function O5X takes integer XVX returns integer
	local integer i = 1
	loop
	exitwhen i > HeroTypeMaxCount
		if XVX == HeroListTypeId[i] then
			return i
		endif
		set i = i + 1
	endloop
	return 0
endfunction

function GetKillHeroDisplayText takes player deadPlayer, player killerPlayer returns string
	local string s = GetObjectName('n0C8')
	set s = StringReplace(s, "$dead", PlayerColorHex[GetPlayerId(deadPlayer)] +(PlayersName[GetPlayerId((deadPlayer))]) + "|r")
	set s = StringReplace(s, "$killer", PlayerColorHex[GetPlayerId(killerPlayer)] +(PlayersName[GetPlayerId((killerPlayer))]) + "|r")
	return s
endfunction
