function DMO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or(GetTriggerEventId() == EVENT_UNIT_DAMAGED and(IsSoldierTypeId(GetUnitTypeId(GetEventDamageSource())) == false and(GetOwningPlayer(GetEventDamageSource()) != NeutralCreepPlayer) and GetEventDamage()> 0) or DMV) then
		call UnitRemoveAbility(targetUnit,'B0CG')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set targetUnit = null
	return false
endfunction
function DPO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 0)
	local unit targetUnit = LoadUnitHandle(HY, h, 1)
	local integer c = LoadInteger(HY, h, 0)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or c == 0 then
		call UnitRemoveAbility(targetUnit,'A3B2')
		call UnitRemoveAbility(targetUnit,'B3B2')
		call RemoveSavedHandle(HY, GetHandleId(targetUnit),'EURN')
		call DestroyTrigger(t)
		call FlushChildHashtable(HY, h)
	else
		call SaveInteger(HY, h, 0, c -1)
		call UnitDamageTargetEx(SQX(whichUnit), targetUnit, 3, 150. / 8.)
	endif
	set whichUnit = null
	set targetUnit = null
	set t = null
	return false
endfunction
function DQO takes unit Q4X, unit to returns nothing
	local trigger t
	local integer h
	if HaveSavedHandle(HY, GetHandleId(to),'EURN') then
		set t = LoadTriggerHandle(HY, GetHandleId(to),'EURN')
		set h = GetHandleId(t)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call SaveTriggerHandle(HY, GetHandleId(to),'EURN', t)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerRegisterDeathEvent(t, to)
		call TriggerAddCondition(t, Condition(function DPO))
		call SaveUnitHandle(HY, h, 1, to)
	endif
	call SaveUnitHandle(HY, h, 0, Q4X)
	call SaveInteger(HY, h, 0, 8)
	call UnitAddPermanentAbility(to,'A3B2')
	set t = null
endfunction
function HHE takes nothing returns nothing
	local trigger t
	local integer h
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local unit dummyCaster
	local integer i = 0
	local boolean b = false
	local boolean C3O = false
	local integer charges
	if targetUnit == null then
		set targetUnit = GetTriggerUnit()
	endif
	set dummyCaster = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
	loop
	exitwhen i > 5 or C3O
		if GetItemIndex(UnitItemInSlot(whichUnit, i)) == Item_UrnOfShadows then
			set charges = GetItemCharges(UnitItemInSlot(whichUnit, i))
			if charges > 0 then
				set b = true
				set charges = charges -1
			else
				set C3O = true
				set b = false
			endif
		endif
		set i = i + 1
	endloop
	if b then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		if IsUnitAlly(targetUnit, GetOwningPlayer(whichUnit)) then
			if GetUnitAbilityLevel(targetUnit,'B0CG') == 0 then
				call UnitAddAbility(dummyCaster,'A1MM')
				call IssueTargetOrderById(dummyCaster, 852609, targetUnit)
				//call O0O(400, 0, 8,'B0CG', targetUnit)

				call UnitAddBuffByPolarity(whichUnit, targetUnit, 'B0CG', 1, 8., true, BUFF_LEVEL1)
			endif
			call SaveUnitHandle(HY, h, 17, targetUnit)
			call TriggerRegisterTimerEvent(t, 8, false)
			call TriggerRegisterDeathEvent(t, targetUnit)
			call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
			call TriggerAddCondition(t, Condition(function DMO))
		else
			call DQO(whichUnit, targetUnit)
		endif
	endif
	set whichUnit = null
	set dummyCaster = null
	set targetUnit = null
	set t = null
endfunction
