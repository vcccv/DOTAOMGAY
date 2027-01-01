function ISO takes unit u returns nothing
	call UnitAddAbilityToTimed(u,'A263', 1, 5,'B08N')
endfunction
function ITO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		if GetEventDamageSource() == whichUnit and GetEventDamage()> 0 then
			if FK then
				call FlushChildHashtable(HY, h)
				call DestroyTrigger(t)
				call ISO(targetUnit)
			endif
		endif
	endif
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function IUO takes nothing returns nothing
	local unit whichUnit = GetAttacker()
	local unit targetUnit = GetTriggerUnit()
	local trigger t
	local integer h
	if ((LoadInteger(HY,(GetHandleId((whichUnit))),(4309))) != 1) then
		call StartTimedUnitFlag(whichUnit, 4309, .2)
		if GetUnitPseudoRandom(whichUnit,'MAIM'+ 1, 16) then
			set t = CreateTrigger()
			set h = GetHandleId(t)
			call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
			call TriggerRegisterTimerEvent(t, 2.5, false)
			call TriggerAddCondition(t, Condition(function ITO))
			call SaveUnitHandle(HY, h, 2,(whichUnit))
			call SaveUnitHandle(HY, h, 17,(targetUnit))
		endif
	endif
	set whichUnit = null
	set targetUnit = null
	set t = null
endfunction
function DVD takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local real IWO =(LoadReal(HY,(GetHandleId(whichUnit)), 693))
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or IWO <(GetGameTime()) then
		call UnitRemoveAbility(whichUnit,'A264')
		call UnitRemoveAbility(whichUnit,'B02I')
		call SaveReal(HY,(GetHandleId(whichUnit)), 693,(0 * 1.))
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set whichUnit = null
	return false
endfunction
function IYO takes unit u returns nothing
	call UnitAddAbilityToTimed(u,'A264', 1, 4,'B02I')
endfunction
function IZO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		if GetEventDamageSource() == whichUnit and GetEventDamage()> 0 and(EXGetEventDamageData(1) != 0) then
			if FK then
				call FlushChildHashtable(HY, h)
				call DestroyTrigger(t)
				call IYO(targetUnit)
			endif
		endif
	endif
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function I_O takes nothing returns nothing
	local unit whichUnit = GetAttacker()
	local unit targetUnit = GetTriggerUnit()
	local trigger t
	local integer h
	if ((LoadInteger(HY,(GetHandleId((whichUnit))),(4309))) == 1) == false then
		call StartTimedUnitFlag(whichUnit, 4309, .2)
		if GetUnitPseudoRandom(whichUnit,'MAIM', 15) then
			set t = CreateTrigger()
			set h = GetHandleId(t)
			call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
			call TriggerRegisterTimerEvent(t, 2.5, false)
			call TriggerAddCondition(t, Condition(function IZO))
			call SaveUnitHandle(HY, h, 2,(whichUnit))
			call SaveUnitHandle(HY, h, 17,(targetUnit))
		endif
	endif
	set whichUnit = null
	set targetUnit = null
	set t = null
endfunction
