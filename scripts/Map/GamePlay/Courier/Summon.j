function GME takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	local real a = GetUnitFacing(u)
	local unit c = CreateUnit(GetOwningPlayer(u), AUO(GetOwningPlayer(u)), x, y, a)
	call ZOX(c)
	call GroupAddUnit(KX, c)
	call SaveUnitHandle(OtherHashTable, GetHandleId(GetOwningPlayer(u)),'COUR', HJX(GetOwningPlayer(u)))
	call SetUnitPosition(c, x + 25 * Cos(a * bj_DEGTORAD), y + 25 * Sin(a * bj_DEGTORAD))
	call MUInitMessenger(c)
	if W3[GetPlayerId(GetOwningPlayer(c))]== false then
		call UnitRemoveType(c, UNIT_TYPE_PEON)
	else
		call UnitAddType(c, UNIT_TYPE_PEON)
	endif
	set c = null
	set u = null
endfunction
// 召唤信使
function GPE takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local unit Y1X = CreateUnit(GetOwningPlayer(u), AWO(GetOwningPlayer(u)), GetUnitX(u), GetUnitY(u), GetUnitFacing(u))
	call MUInitMessenger(Y1X)
	call ZOX(Y1X)
	call GroupAddUnit(KX, Y1X)
	call SaveUnitHandle(OtherHashTable, GetHandleId(GetOwningPlayer(u)),'COUR', HJX(GetOwningPlayer(u)))
	if W3[GetPlayerId(GetOwningPlayer(Y1X))]== false then
		call UnitRemoveType(Y1X, UNIT_TYPE_PEON)
	else
		call UnitAddType(Y1X, UNIT_TYPE_PEON)
	endif
	call ASO(Y1X)
	set Y1X = null
	set u = null
endfunction
