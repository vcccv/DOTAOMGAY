function C0O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer c = LoadInteger(HY, GetHandleId(u),'BMON')-1
	if c == 0 then
		call RemoveSavedBoolean(HY, GetHandleId(u),'BMON')
		call RemoveSavedInteger(HY, GetHandleId(u),'BMON')
		call UnitRemoveAbility(u,'A43C')
	else
		call SaveInteger(HY, GetHandleId(u),'BMON', c)
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set u = null
	set t = null
	return false
endfunction
function HVE takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = GetTriggerUnit()
	call TriggerRegisterTimerEvent(t, 3.0, false)
	call TriggerAddCondition(t, Condition(function C0O))
	call UnitAddPermanentAbility(whichUnit,'A43C')
	call SaveBoolean(HY, GetHandleId(whichUnit),'BMON', true)
	call SaveInteger(HY, GetHandleId(whichUnit),'BMON', LoadInteger(HY, GetHandleId(whichUnit),'BMON') + 1)
	call SaveUnitHandle(HY, h, 0, whichUnit)
	set t = null
	set whichUnit = null
endfunction
