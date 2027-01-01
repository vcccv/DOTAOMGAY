function Z9X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit ZSX =(LoadUnitHandle(HY, h, 92))
	local unit trigUnit =(LoadUnitHandle(HY, h, 2))
	local real x
	local real y
	local integer i
	local player p = GetOwningPlayer(trigUnit)
	local item whichItem
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		if GetTriggerUnit() == trigUnit or IsUnitDeath(trigUnit) then
			call ZLX(ZSX)
		endif
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_POINT_ORDER then
		set i = GetIssuedOrderId()
		if (LoadInteger(HY, h, 679)) == 1 then
			call SaveInteger(HY, h, 679, 0)
		elseif i != 852100 and i != 852090 and i != 851973 and i != 851986 and not(i >= 852002 and i <= 852013) then
			call FlushChildHashtable(HY, h)	//不确定新增
			call DestroyTrigger(t)
			call UPV(ZSX, "被中断")
		endif
	else
		if GetUnitDistanceEx(ZSX, trigUnit)< 350 then
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
			if IsUnitDeath(trigUnit) == false then
				call Z3X(ZSX, trigUnit, false, 0)
				call ZTX(ZSX, trigUnit)
			endif
			call ZLX(ZSX)
			call UPV(ZSX, "回家")
		else
			call ZYX(GetHandleId(t))
			call UPV(ZSX, "运送给 " + PlayerColorHex[GetPlayerId(GetOwningPlayer(trigUnit))] + PlayersName[GetPlayerId(GetOwningPlayer(trigUnit))] + "|r")
		endif
	endif
	set t = null
	set ZSX = null
	set trigUnit = null
	set whichItem = null
	return false
endfunction
function VVO takes unit u, boolean b returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit mns = GetSellingUnit()
	local integer id =(LoadInteger(HY,(GetHandleId(mns)), 8000))
	if u != null then
		if u !=(LoadUnitHandle(HY,(GetHandleId(mns)),(8002 + id))) and b then
			set id = id + 1
			call SaveInteger(HY,(GetHandleId(mns)), 8000,(id))
			call SaveUnitHandle(HY,(GetHandleId(mns)),(8002 + id),(u))
		endif
		call SaveReal(HY, h, 677,((GetUnitX(u))* 1.))
		call SaveReal(HY, h, 678,((GetUnitY(u))* 1.))
		call IssueTargetOrderById(mns, 851986, u)
		call TriggerRegisterDeathEvent(t, mns)
		call TriggerRegisterDeathEvent(t, u)
		call TriggerRegisterUnitEvent(t, mns, EVENT_UNIT_ISSUED_ORDER)
		call TriggerRegisterUnitEvent(t, mns, EVENT_UNIT_ISSUED_TARGET_ORDER)
		call TriggerRegisterUnitEvent(t, mns, EVENT_UNIT_ISSUED_POINT_ORDER)
		call TriggerRegisterTimerEvent(t, .2, true)
		call TriggerAddCondition(t, Condition(function Z9X))
		call SaveUnitHandle(HY, h, 2,(u))
		call SaveUnitHandle(HY, h, 92,(mns))
	endif
	set t = null
	set mns = null
endfunction
function VOO takes nothing returns nothing
	local item whichItem = GetEnumItem()
	local player p = ZO
	local integer id = GetPlayerId(p)
	if GetWidgetLife(whichItem)> 0 and GetItemPlayer(whichItem) == p and IsItemVisible(whichItem) then
		call SetItemPosition(whichItem, CirclesX[id], CirclesY[id])
		call UnitAddItem(CTV, whichItem)
	endif
	set whichItem = null
	set p = null
endfunction
function VRO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 53))
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local player p = LoadPlayerHandle(HY, h, 50)
	set ZO = p
	set CTV = whichUnit
	if IsPlayerSentinel(p) then
		call EnumItemsInRect(gg_rct_SentinelFountainOfLifeRange, null, function VOO)
	else
		call EnumItemsInRect(gg_rct_ScourgeFountainOfLifeRange, null, function VOO)
	endif
	if GetTriggerEvalCount(t) == 3 then
		call KillUnit(u)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set u = null
	set whichUnit = null
	return false
endfunction
function VIO takes unit trigUnit returns nothing
	local unit u = GetSoldUnit()
	local integer i = 0
	local item whichItem
	local integer id = GetPlayerId(GetOwningPlayer(u))
	local region r = CreateRegion()
	local trigger t
	local integer h
	local unit whichUnit = GetSellingUnit()
	local player p = GetOwningPlayer(u)
	if IsPlayerSentinel(GetOwningPlayer(u)) then
		call RegionAddRect(r, gg_rct_SentinelFountainOfLifeRange)
	else
		call RegionAddRect(r, gg_rct_ScourgeFountainOfLifeRange)
	endif
	if IsUnitInRegion(r, whichUnit) then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, .05, true)
		call TriggerAddCondition(t, Condition(function VRO))
		call SaveUnitHandle(HY, h, 53,(u))
		call SavePlayerHandle(HY, h, 50, p)
		call SaveUnitHandle(HY, h, 2,(whichUnit))
		loop
		exitwhen i > 5
			set whichItem = UnitItemInSlot(whichUnit, i)
			if IsItemRuneMagicalBottleByIndex(GetItemIndexEx(whichItem)) == false and GetItemIndexEx(whichItem) != Item_AegisOfTheImmortal then
				call UnitRemoveItemFromSlot(whichUnit, i)
				if IsUnitInRegion(r, whichUnit) and IsPlayerAlly(GetItemPlayer(whichItem), GetOwningPlayer(whichUnit)) then
					set id = GetPlayerId(GetItemPlayer(whichItem))
					call SetItemPosition(whichItem, CirclesX[id], CirclesY[id])
				endif
			endif
			set i = i + 1
		endloop
	endif
	call RemoveRegion(r)
	set u = null
	set r = null
	set t = null
	set whichItem = null
	set whichUnit = null
endfunction
