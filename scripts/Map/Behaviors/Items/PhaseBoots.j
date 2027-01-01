function CYO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if GetTriggerEventId() == EVENT_UNIT_SPELL_CAST then
		call UnitRemoveAbility(GetTriggerUnit(),'A3CQ')
		call UnitRemoveAbility(GetTriggerUnit(),'A3K1')
		call UnitRemoveAbility(GetTriggerUnit(),'B09Y')
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set u = null
	set t = null
	return false
endfunction

function PhaseBootsBuffOnAdd takes nothing returns nothing
	local unit whichUnit = MHEvent_GetUnit()
	call UnitIncPhasedMovementCount(whichUnit)
	set whichUnit = null
endfunction
function PhaseBootsBuffOnRemove takes nothing returns nothing
	local unit whichUnit = MHEvent_GetUnit()
	call UnitDecPhasedMovementCount(whichUnit)
	set whichUnit = null
endfunction

function CZO takes unit u returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_SPELL_CAST)
	call TriggerRegisterTimerEvent(t, 2.5, false)
	call TriggerRegisterDeathEvent(t, u)
	call TriggerAddCondition(t, Condition(function CYO))
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)

	call RegisterAbilityAddMethod('A05C', "PhaseBootsBuffOnAdd")
	call RegisterAbilityRemoveMethod('A05C', "PhaseBootsBuffOnRemove")

	if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) then
		call UnitAddAbilityToTimed(u,'A3K1', 1, 2.5,'B09Y')
	else
		call UnitAddAbilityToTimed(u,'A3CQ', 1, 2.5,'B09Y')
	endif
	set t = null
endfunction
function C_O takes unit u returns nothing
	if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) then
		call UZV(u,'I0T8')
	else
		call UZV(u,'I0TA')
	endif
endfunction
function G9E takes nothing returns nothing
	call UnitRemoveBEimAbility(GetTriggerUnit())
	if GetUnitAbilityLevel(GetTriggerUnit(),'Bpsh')> 0 then
		call UnitRemoveAbility(GetTriggerUnit(),'Bpsh')
	endif
	//if IsUnitType(GetTriggerUnit(), UNIT_TYPE_FLYING) then
	call CZO(GetTriggerUnit())
	//else
	//	call C_O(GetTriggerUnit())
	//endif
endfunction
