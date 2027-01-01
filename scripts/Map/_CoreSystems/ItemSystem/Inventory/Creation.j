function HMX takes item it, player p returns nothing
	local unit u = HJX(p)
	if u == null then
		return
	endif
	if UnitItemInSlot(u, 0) == null or UnitItemInSlot(u, 1) == null or UnitItemInSlot(u, 2) == null or UnitItemInSlot(u, 3) == null or UnitItemInSlot(u, 4) == null or UnitItemInSlot(u, 5) == null then
		call UnitAddItem(u, it)
	else
		set TempUnit = u
		call RemoveItem(it)
		call ExecuteFunc("HPX")
	endif
	set u = null
endfunction
// 可拾取版本
function DeferredCreateItemOnExpired takes nothing returns boolean
	local trigger t 	  = GetTriggeringTrigger()
	local integer h 	  = GetHandleId(t)
	local integer itemId  = (LoadInteger(HY, h, 74))
	local real	  x 	  = (LoadReal(HY, h, 6))
	local real	  y 	  = (LoadReal(HY, h, 7))
	local player  p 	  = (LoadPlayerHandle(HY, h, 54))
	local boolean charged = (LoadBoolean(HY, h, 75))
	local integer charges = (LoadInteger(HY, h, 76))
	local item 	  newItem = CreateItem(itemId, x, y)
	call SetItemPlayer(newItem, p, true)
	call SetItemUserData(newItem, 0)
	if IsItemDeathDrop(newItem) then
		call SetItemInvulnerable(newItem, true)
	endif
	if charged then
		call SetItemCharges(newItem, charges)
	endif
	if itemId == ItemPowerUpId[Recipe_FlyingCourier] then
		call HMX(newItem, p)
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set p = null
	set newItem = null
	return false
endfunction
function DeferredCreateItem takes integer itemId, real x, real y, player p, boolean charged, integer charges returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SaveInteger(HY, h, 74,(itemId))
	call SaveReal(HY, h, 6,((x)* 1.))
	call SaveReal(HY, h, 7,((y)* 1.))
	call SavePlayerHandle(HY, h, 54,(p))
	call SaveBoolean(HY, h, 75,(charged))
	call SaveInteger(HY, h, 76,(charges))
	call TriggerAddCondition(t, Condition(function DeferredCreateItemOnExpired))
	call TriggerRegisterTimerEvent(t, 0, false)
	set t = null
endfunction

function CreatePickableItem takes integer itemId, real x, real y, player p, boolean charged, integer charges returns item
	local item newItem
	set newItem = CreateItem(itemId, x, y)
	call SetItemPlayer(newItem, p, true)
	call SetItemUserData(newItem, 0)
	if IsItemDeathDrop(newItem) then
		call SetItemInvulnerable(newItem, true)
	endif
	if charged then
		call SetItemCharges(newItem, charges)
	endif
	if itemId == ItemPowerUpId[Recipe_FlyingCourier] then
		call HMX(newItem, p)
	endif
	set bj_lastCreatedItem = newItem
	set newItem = null
	return bj_lastCreatedItem
endfunction
