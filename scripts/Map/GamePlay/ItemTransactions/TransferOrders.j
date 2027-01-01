function R6O takes nothing returns nothing
	local unit u = GetEnumUnit()
	local integer i = 0
	local player p = GetOwningPlayer(GetTriggerUnit())
	local item whichItem
	local integer id = GetPlayerId(p)
	loop
	exitwhen i > 5
		set whichItem = UnitItemInSlot(u, i)
		if whichItem != null and GetItemPlayer(whichItem) == p then
			call UnitRemoveItem(u, whichItem)
			call SetItemPosition(whichItem, CirclesX[id], CirclesY[id])
		endif
		set i = i + 1
	endloop
	set u = null
	set p = null
	set whichItem = null
endfunction
function R7O takes nothing returns nothing
	local item whichItem = GetEnumItem()
	local unit u = C4V
	local player p = GetOwningPlayer(u)
	local integer id = GetPlayerId(p)
	if GetWidgetLife(whichItem)> 0 and GetItemPlayer(whichItem) == p then
		call SetItemPosition(whichItem, CirclesX[id], CirclesY[id])
		call UnitAddItem(CirclesUnit[id], whichItem)
	endif
	set whichItem = null
	set u = null
	set p = null
endfunction
function R8O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 53))
	set C4V = u
	if IsPlayerSentinel(GetOwningPlayer(C4V)) then
		call EnumItemsInRect(gg_rct_SentinelFountainOfLifeRange, null, function R7O)
	else
		call EnumItemsInRect(gg_rct_ScourgeFountainOfLifeRange, null, function R7O)
	endif
	if GetTriggerEvalCount(t) == 2 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set u = null
	return false
endfunction
function R9O takes nothing returns boolean
	return IsUnitCourier(GetFilterUnit())
endfunction

function G7E takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local integer i = 0
	local group g = AllocationGroup(21)
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 1300, Condition(function R9O))
	call ForGroup(g, function R6O)
	call DeallocateGroup(g)
	call TriggerRegisterTimerEvent(t, .1, true)
	call TriggerAddCondition(t, Condition(function R8O))
	call SaveUnitHandle(HY, h, 53,(u))
	set u = null
	set g = null
	set t = null
endfunction
function G6E takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local integer i = 0
	local item whichItem
	local integer id = GetPlayerId(GetOwningPlayer(u))
	local region r = CreateRegion()
	if IsPlayerSentinel(GetOwningPlayer(u)) then
		call RegionAddRect(r, gg_rct_SentinelFountainOfLifeRange)
	else
		call RegionAddRect(r, gg_rct_ScourgeFountainOfLifeRange)
	endif
	loop
	exitwhen i > 5
		set whichItem = UnitItemInSlot(u, i)
		if IsItemRuneMagicalBottleByIndex(GetItemIndexEx(whichItem)) == false and GetItemIndexEx(whichItem) != Item_AegisOfTheImmortal then
			call UnitRemoveItemFromSlot(u, i)
			if (GetUnitTypeId(u)=='ncop' or IsUnitInRegion(r, u)) and IsPlayerAlly(GetItemPlayer(whichItem), GetOwningPlayer(u)) then
				set id = GetPlayerId(GetItemPlayer(whichItem))
				call SetItemPosition(whichItem, CirclesX[id], CirclesY[id])
			endif
		endif
		set i = i + 1
	endloop
	call RemoveRegion(r)
	set u = null
	set whichItem = null
	set r = null
endfunction
