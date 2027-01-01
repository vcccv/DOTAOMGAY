function FFO takes nothing returns nothing
	call SetUnitState(GetEnumUnit(), UNIT_STATE_MANA, GetUnitState(GetEnumUnit(), UNIT_STATE_MANA) + 135)
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIma\\AImaTarget.mdl", GetEnumUnit(), "origin"))
endfunction
function FGO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local group g = AllocationGroup(42)
	set TempUnit = whichUnit
	call GroupEnumUnitsInArea(g, GetUnitX(whichUnit), GetUnitY(whichUnit), 900, Condition(function D2X))
	call ForGroup(g, function FFO)
	call DeallocateGroup(g)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set g = null
	set whichUnit = null
	set t = null
	return false
endfunction
function HPE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local trigger t
	if GetSpellAbilityId()=='A0K7' then
		if GetUnitTypeId(whichUnit)!='H00J' then
			set t = CreateTrigger()
			call TriggerRegisterTimerEvent(t, 0, false)
			call TriggerAddCondition(t, Condition(function FGO))
			call SaveUnitHandle(HY,(GetHandleId(t)), 2,(whichUnit))
			set t = null
		elseif GetUnitTypeId(whichUnit)=='H00J' then
			call SetUnitState(whichUnit, UNIT_STATE_MANA, GetUnitState(whichUnit, UNIT_STATE_MANA) + 25)
		endif
	endif
	set whichUnit = null
endfunction
