function D3O takes nothing returns boolean
	return(IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsNotAncientOrBear(GetFilterUnit())) != null
endfunction
function D4O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 2))
	if GetUnitAbilityLevel(u,'Bdet') == 0 or LoadReal(HY, GetHandleId(u),'AItb') + 12 < GetGameTime() then
		call UnitRemoveAbility(u,'A2SJ')
		call UnitRemoveAbility(u,'B0GR')
		call UnitRemoveAbility(u,'Bdet')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		if IsUnitCloaked(u) then
			if GetUnitAbilityLevel(u,'B0GR') == 0 then
				call UnitAddPermanentAbility(u,'A2SJ')
			endif
		else
			if GetUnitAbilityLevel(u,'B0GR')> 0 then
				call UnitRemoveAbility(u,'A2SJ')
				call UnitRemoveAbility(u,'B0GR')
			endif
		endif
	endif
	set u = null
	set t = null
	return false
endfunction
function D5O takes nothing returns nothing
	local unit u = GetEnumUnit()
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .02, true)
	call TriggerRegisterDeathEvent(t, u)
	call TriggerAddCondition(t, Condition(function D4O))
	call SaveReal(HY, GetHandleId(u),'AItb', GetGameTime())
	call SaveUnitHandle(HY, h, 2,(u))
	set t = null
	set u = null
endfunction
function H8E takes nothing returns nothing // 撒粉
	local group g = AllocationGroup(41)
	local unit u = GetTriggerUnit()
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 1075, Condition(function D3O))
	call ForGroup(g, function D5O)
	call DeallocateGroup(g)
	set g = null
	set u = null
endfunction
