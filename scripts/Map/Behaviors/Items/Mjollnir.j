function BWO takes unit u, real d returns boolean
	if IsUnitType(u, UNIT_TYPE_HERO) or IsUnitWard(u) then
		return d > 5
	endif
	return true
endfunction
function BYO takes unit u returns unit
	local group g
	if not IsUnitWard(u) then
		return u
	endif
	set TempUnit = GetTriggerUnit()
	set g = AllocationGroup(28)
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 900, Condition(function DKX))
	set DDV = FirstOfGroup(g)
	call DeallocateGroup(g)
	set g = null
	return DDV
endfunction
function BZO takes nothing returns nothing
	local unit u
	if SA > 0 then
		set SA = SA -1
		set u = CreateUnit(GetOwningPlayer(TA),'e00E', GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 0)
		call UnitAddAbility(u,'A0K6')
		call IssueTargetOrderById(u, 852587, GetEnumUnit())
		set u = null
	endif
endfunction
function B_O takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit dummyCaster
	local unit u = LoadUnitHandle(HY, h, 0)
	local group g
	if GetUnitAbilityLevel(u,'A3KI') == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
		set g = AllocationGroup(29)
		set u =(LoadUnitHandle(HY, h, 2))
		set dummyCaster = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 0)
		call StartTimedUnitFlag(GetTriggerUnit(), 4257, 1)
		call UnitAddAbility(dummyCaster,'A0K6')
		set TA = u
		set SA = 6
		call GroupEnumUnitsInRange(g, GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 925, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
		if GetUnitDistanceEx(GetTriggerUnit(), GetEventDamageSource())< 900 then
			if IssueTargetOrderById(dummyCaster, 852587, BYO(GetEventDamageSource())) then
				set SA = 5
			endif
		endif
		call ForGroup(g, function BZO)
		call DeallocateGroup(g)
		set g = null
	endif
	set t = null
	set dummyCaster = null
	set u = null
endfunction
function B0O takes nothing returns boolean
	if GetTriggerEventId() != EVENT_UNIT_DAMAGED or(BWO(GetEventDamageSource(), GetEventDamage()) and IsUnitEnemy(GetEventDamageSource(), GetOwningPlayer(GetTriggerUnit())) and GetRandomInt(1, 100)< 21 and LoadInteger(HY, GetHandleId(GetTriggerUnit()), 4257) != 1) then
		call B_O()
	endif
	return false
endfunction
function G2E takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	if targetUnit == null then
		set targetUnit = whichUnit
	endif
	call UnitAddAbilityToTimed(targetUnit,'A3KI', 1, 15,'B3KI')
	call TriggerRegisterTimerEvent(t, .1, true)
	call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
	call TriggerAddCondition(t, Condition(function B0O))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveUnitHandle(HY, h, 0, targetUnit)
	set t = null
	set whichUnit = null
	set targetUnit = null
endfunction
function B1O takes unit sourceUnit, unit targetUnit returns nothing
	local integer id = 0
	local integer probability = 0
	local unit dummyUnit
	if GetUnitAbilityLevel(sourceUnit,'A0JH')> 0 then
		set id ='A0JK'
		set probability = 25
	else
		set id ='A0FK'
		set probability = 25
	endif
	if GetUnitPseudoRandom(sourceUnit, id, probability) then
		set dummyUnit = CreateUnit(GetOwningPlayer(sourceUnit),'e00E', GetUnitX(sourceUnit), GetUnitY(sourceUnit), 0)
		call UnitAddAbility(dummyUnit, id)
		call IssueTargetOrderById(dummyUnit, 852119, targetUnit)
		set dummyUnit = null
	endif
endfunction
