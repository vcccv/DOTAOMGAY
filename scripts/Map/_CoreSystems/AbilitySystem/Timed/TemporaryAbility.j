function N_X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 14))
	local integer id =(LoadInteger(HY, h, 52))
	if u != null then
		call UnitRemoveAbility(u, id)
		call UnitRemoveAbility(u, 'B041')
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set u = null
	return false
endfunction
function N1X takes unit u, integer id, real time returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call UnitAddPermanentAbility(u, id)
	call TriggerRegisterTimerEvent(t, time, false)
	call TriggerAddCondition(t, Condition(function N_X))
	call SaveUnitHandle(HY, h, 14,(u))
	call SaveInteger(HY, h, 52,(id))
	set t = null
endfunction
