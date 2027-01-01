function FTO takes unit u returns nothing
	call SetWidgetLife(u, GetUnitState(u, UNIT_STATE_MAX_LIFE))
	call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MAX_MANA))
endfunction
function FUO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 14))
	call FTO(u)
	call L8X(u)
	call ClearSelectionForPlayer(GetOwningPlayer(u))
	call SelectUnitAddForPlayer(u, GetOwningPlayer(u))
	call KPX(u)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set u = null
	return false
endfunction
function FWO takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local real x
	local real y
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call StoreDrCacheData("AegisOff", GetPlayerId(GetOwningPlayer(u)))
	call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(u),'o01P', GetUnitX(u), GetUnitY(u), 0),'BTLF', 5)
	set E7V = null
	call TriggerRegisterTimerEvent(t, 5, false)
	call TriggerAddCondition(t, Condition(function FUO))
	call SaveUnitHandle(HY, h, 14,(u))
	call StartTimedUnitFlag(u, 4304, 5)
	set t = null
	set u = null
endfunction
function FYO takes nothing returns nothing
	if GetItemIndex(GetManipulatedItem()) == Item_AegisOfTheImmortal then
		call FWO()
	endif
endfunction
