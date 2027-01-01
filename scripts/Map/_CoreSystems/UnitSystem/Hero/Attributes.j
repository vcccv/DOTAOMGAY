function GetHeroMainAttributesType takes unit whichUnit returns integer
	return MHHero_GetPrimaryAttr(whichUnit)
endfunction
function GetHeroMaxAttributeValue takes unit u returns integer
	local integer int = GetHeroInt(u, true)
	local integer agi = GetHeroAgi(u, true)
	local integer str = GetHeroStr(u, true)
	return IMaxBJ(IMaxBJ(str, int), agi)
endfunction
function GerHeroMainAttributesValue takes unit u returns integer
	local integer i = GetHeroMainAttributesType(u)
	if i == HERO_ATTRIBUTE_INT then
		return GetHeroInt(u, true)
	endif
	if i == HERO_ATTRIBUTE_AGI then
		return GetHeroAgi(u, true)
	endif
	if i == HERO_ATTRIBUTE_STR then
		return GetHeroStr(u, true)
	endif
	return 0
endfunction

function RNX takes unit trigUnit returns integer
	local integer level = GetHeroLevel(trigUnit)
	if level == 1 then
		return  100 
	elseif level == 2 then
		return  120
	elseif level == 3 then
		return  140
	elseif level == 4 then
		return  160
	elseif level == 5 then
		return  180
	else
		return  100 * level -320
	endif
	return 0
endfunction
