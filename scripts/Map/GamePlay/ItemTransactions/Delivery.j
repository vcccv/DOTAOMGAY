function ZLX takes unit u returns nothing
	local real x
	local real y
	if GetPlayerTeam(GetOwningPlayer(u)) == 0 then
		set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	call USV(u, 851986, x, y)
	call UPV(u, "回家")
endfunction
function ZMX takes nothing returns nothing
	local item whichItem = GetEnumItem()
	if GetWidgetLife(whichItem)> 0 and GetItemPlayer(whichItem) == CMV and CSV == 0 then
		set CSV = CSV + 1
		call UnitAddItem(CPV, whichItem)
	endif
	set whichItem = null
endfunction
function ZPX takes nothing returns nothing
	local item whichItem = GetEnumItem()
	if GetWidgetLife(whichItem)> 0 and GetItemPlayer(whichItem) == CMV then
		call UnitAddItem(CQV, whichItem)
	endif
	set whichItem = null
endfunction
function ZQX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit trigUnit =(LoadUnitHandle(HY, h, 2))
	local unit ZSX =(LoadUnitHandle(HY, h, 92))
	local player p =(LoadPlayerHandle(HY, h, 54))
	local real x =(LoadReal(HY, h, 6))
	local real y =(LoadReal(HY, h, 7))
	local rect r = Rect(x -300, y -300, x + 300, y + 300)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		set CMV = p
		set CPV = trigUnit
		set CQV = ZSX
		call EnumItemsInRect(r, null, function ZPX)
	else
		if GetTriggerEvalCount(t)> 9 then
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
			set CMV = p
			set CPV = trigUnit
			set CQV = ZSX
			call EnumItemsInRect(r, null, function ZPX)
		else
			set CMV = p
			set CPV = trigUnit
			set CSV = 0
			call EnumItemsInRect(r, null, function ZMX)
		endif
	endif
	call RemoveRect(r)
	set t = null
	set trigUnit = null
	set ZSX = null
	set r = null
	return false
endfunction
function ZTX takes unit ZSX, unit trigUnit returns nothing
	local player p = GetOwningPlayer(trigUnit)
	local integer i
	local item whichItem
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real x = GetUnitX(ZSX)
	local real y = GetUnitY(ZSX)
	local integer itemIndex
	if IsTerrainPathable(x, y, PATHING_TYPE_WALKABILITY) then
		set x = GetUnitX(trigUnit)
		set y = GetUnitY(trigUnit)
	endif
	call TriggerRegisterDeathEvent(t, trigUnit)
	call TriggerRegisterTimerEvent(t, .01, true)
	call TriggerAddCondition(t, Condition(function ZQX))
	call SaveUnitHandle(HY, h, 2,(trigUnit))
	call SaveUnitHandle(HY, h, 92,(ZSX))
	call SavePlayerHandle(HY, h, 54,(p))
	call SaveReal(HY, h, 6,((x)* 1.))
	call SaveReal(HY, h, 7,((y)* 1.))
	set i = 0
	loop
	exitwhen i > 5
		set whichItem = UnitItemInSlot(ZSX, i)
		set itemIndex = GetItemIndexEx(whichItem)
		if whichItem != null and GetItemPlayer(whichItem) == p and(itemIndex != Item_MagicalBottle_Invisibility and itemIndex != Item_MagicalBottle_DoubleDamage and itemIndex != Item_MagicalBottle_Haste and itemIndex != Item_MagicalBottle_Regeneration and itemIndex != Item_MagicalBottle_Illusion) then
			call UnitRemoveItem(ZSX, whichItem)
			call SetItemPosition(whichItem, x, y)
		endif
		set i = i + 1
	endloop
	set t = null
	set whichItem = null
endfunction
function ZUX takes unit ZWX returns boolean
	local integer i = GetUnitCurrentOrder(ZWX)
	return(i == 0) or(i == 851975) or(i == 851987) or(i == 851993)
endfunction
function ZYX takes integer h returns nothing
	local unit Y1X = LoadUnitHandle(HY, h, 92)
	local unit targetUnit = LoadUnitHandle(HY, h, 2)
	local real x
	local real y
	local real EOX
	local real ms
	local real I3X
	local real ZZX
	local real Z_X
	local real Z0X
	local real Z1X
	local real hx = GetUnitX(targetUnit)
	local real hy = GetUnitY(targetUnit)
	if (ZUX(targetUnit) == false) then
		set x = GetUnitX(targetUnit)
		set y = GetUnitY(targetUnit)
		set ZZX = LoadReal(HY, h, 677)
		set Z_X = LoadReal(HY, h, 678)
		call SaveReal(HY, h, 677, x * 1.)
		call SaveReal(HY, h, 678, y * 1.)
		set I3X = Atan2(y -Z_X, x -ZZX)
		set EOX = SquareRoot((x -ZZX)*(x -ZZX) +(y -Z_X)*(y -Z_X))/ .2
		set ms = GetHeroMoveSpeed(Y1X)
		set Z0X = GetDistanceBetween(GetUnitX(targetUnit), GetUnitY(targetUnit), GetUnitX(Y1X), GetUnitY(Y1X))
		set Z1X = RAbsBJ(I3X * bj_RADTODEG -GetUnitFacing(Y1X))
		if (Z0X < ms -EOX and ms > EOX) or(Z0X < RMaxBJ(ms, EOX) and Z1X >= 90) then
		else
			set hx = x + EOX * Cos(I3X)
			set hy = y + EOX * Sin(I3X)
		endif
	endif
	call SaveInteger(HY, h, 679, 1)
	call USV(Y1X, 851986, hx, hy)
	set Y1X = null
	set targetUnit = null
endfunction
