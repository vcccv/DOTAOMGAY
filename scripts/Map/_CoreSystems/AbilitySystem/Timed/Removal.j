function B9X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer CVX =(LoadInteger(HY, h, 59))
	if UnitRemoveAbility(targetUnit, CVX) or GetUnitAbilityLevel(targetUnit, CVX) == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CEX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer CVX =(LoadInteger(HY, h, 59))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	if UnitRemoveAbility(targetUnit, CVX) == false then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DEATH)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerAddCondition(t, Condition(function B9X))
		call SaveUnitHandle(HY, h, 17,(targetUnit))
		call SaveInteger(HY, h, 59,(CVX))
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CXX takes unit targetUnit, integer CVX, integer level, real EHX returns nothing
	local trigger t
	local integer h
	if not UnitAlive(targetUnit) then
		return
	endif
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call UnitAddPermanentAbility(targetUnit, CVX)
	call SetUnitAbilityLevel(targetUnit, CVX, level)
	call TriggerRegisterDeathEvent(t, targetUnit)
	call TriggerRegisterTimerEvent(t, EHX, false)
	call TriggerAddCondition(t, Condition(function CEX))
	call SaveUnitHandle(HY, h, 17,(targetUnit))
	call SaveInteger(HY, h, 59,(CVX))
	set t = null
endfunction
function COX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer CVX =(LoadInteger(HY, h, 59))
	local integer CRX =(LoadInteger(HY, h, 59))
	call UnitRemoveAbility(targetUnit, CRX)
	if UnitRemoveAbility(targetUnit, CVX) or GetUnitAbilityLevel(targetUnit, CVX) == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CIX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer T0V =(LoadInteger(HY, h, 59))
	local integer CAX =(LoadInteger(HY, h, 60))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	call UnitRemoveAbility(targetUnit, CAX)
	if UnitRemoveAbility(targetUnit, T0V) == false then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DEATH)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerAddCondition(t, Condition(function COX))
		call SaveUnitHandle(HY, h, 17,(targetUnit))
		call SaveInteger(HY, h, 59,(T0V))
		call SaveInteger(HY, h, 60,(CAX))
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function CNX takes unit targetUnit, integer T0V, integer level, real durtaion, integer CAX returns nothing
	local trigger t
	local integer h
	if not UnitAlive(targetUnit) then
		return
	endif
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call UnitAddPermanentAbility(targetUnit, T0V)
	call SetUnitAbilityLevel(targetUnit, T0V, level)
	call TriggerRegisterDeathEvent(t, targetUnit)
	call TriggerRegisterTimerEvent(t, durtaion, false)
	call TriggerAddCondition(t, Condition(function CIX))
	call SaveUnitHandle(HY, h, 17,(targetUnit))
	call SaveInteger(HY, h, 59,(T0V))
	call SaveInteger(HY, h, 60,(CAX))
	set t = null
endfunction

function BQR takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	if UnitRemoveAbility(LoadUnitHandle(HY, h, 0), LoadInteger(HY, h, 0)) and GetUnitAbilityLevel(LoadUnitHandle(HY, h, 0), LoadInteger(HY, h, 0)) == 0 then
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
	endif
	set t = null
endfunction
function BSR takes unit u, integer id returns nothing
	local timer t
	local integer h
	if UnitRemoveAbility(u, id) == false then
		set t = CreateTimer()
		set h = GetHandleId(t)
		call TimerStart(t, .5, true, function BQR)
		call SaveUnitHandle(HY, h, 0, u)
		call SaveInteger(HY, h, 0, id)
		set t = null
	endif
endfunction
