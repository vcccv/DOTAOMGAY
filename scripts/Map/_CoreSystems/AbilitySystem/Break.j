function B6O takes nothing returns nothing
	call UnitRemoveAbility(GetEnumUnit(),'BVA1')
	call UnitRemoveAbility(GetEnumUnit(),'BVA2')
	call UnitRemoveAbility(GetEnumUnit(),'BVA3')
	call UnitRemoveAbility(GetEnumUnit(),'BVA4')
endfunction
function B7O takes nothing returns boolean
	return IsUnitAlly(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
function B8O takes nothing returns boolean
	return (B7O() and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO))
endfunction
function B9O takes unit u, player p, boolean b returns nothing
	local group g
	call SetPlayerAbilityAvailable(p,'A1J2', b)
	call SetPlayerAbilityAvailable(p,'A1IT', b)
	call SetPlayerAbilityAvailable(p,'A1J1', b)
	call SetPlayerAbilityAvailable(p,'A1J0', b)
	call SetPlayerAbilityAvailable(p,'A1IS', b)
	call SetPlayerAbilityAvailable(p,'A34E', b)
	call SetPlayerAbilityAvailable(p,'A34F', b)
	call SetPlayerAbilityAvailable(p,'A0AH', b)
	call SetPlayerAbilityAvailable(p,'A09E', b)
	if b == false then
		call UnitRemoveAbility(u,'B03X')
	endif
	if b == false then
		call UnitRemoveAbility(u,'BOac')
	endif
	if b == false then
		call UnitRemoveAbility(u,'B01W')
	endif
	if GetUnitAbilityLevel(u,'P279')> 0 or GetUnitAbilityLevel(u,'A3BF')> 0 and IsUnitIllusion(u) == false then
		if b then
			call UnitRemoveAbility(u,'A3BF')
		else
			call UnitAddPermanentAbility(u,'A3BF')
			call SetAllPlayerAbilityUnavailable('A3BF')
		endif
	endif
	if b == false then
		call UnitRemoveAbility(u,'B00E')
	endif
	if GetUnitAbilityLevel(u,'P135')> 0 or GetUnitAbilityLevel(u,'A373')> 0 and IsUnitIllusion(u) == false then
		if b then
			call UnitRemoveAbility(u,'A374')
		else
			call UnitAddPermanentAbility(u,'A374')
			call SetAllPlayerAbilityUnavailable('A374')
		endif
	endif
	if b == false then
		call UnitRemoveAbility(u,'B07M')
	endif
	call SetPlayerAbilityAvailable(p,'P131', b)
	if GetUnitAbilityLevel(u,'P131')> 0 and IsUnitIllusion(u) == false then
		if b then
			call UnitRemoveAbility(u,'A375')
		else
			call UnitAddPermanentAbility(u,'A375')
			call SetUnitAbilityLevel(u,'A375', GetUnitAbilityLevel(u,'P131'))
		endif
	endif
	call SetPlayerAbilityAvailable(p,'A03B', b)
	call SetPlayerAbilityAvailable(p,'A0ZJ', b)
	call SetPlayerAbilityAvailable(p,'A0ZI', b)
	call SetPlayerAbilityAvailable(p,'A0ZH', b)
	call SetPlayerAbilityAvailable(p,'A0ZG', b)
	if b == false then
		call UnitRemoveAbility(u,'B09B')
		call UnitRemoveAbility(u,'B09A')
		call UnitRemoveAbility(u,'B097')
		call UnitRemoveAbility(u,'B09D')
	endif
	if b == false then
		call UnitRemoveAbility(u,'BVA1')
		call UnitRemoveAbility(u,'BVA2')
		call UnitRemoveAbility(u,'BVA3')
		call UnitRemoveAbility(u,'BVA4')
	endif
	if b == false then
		set g = AllocationGroup(30)
		set TempUnit = u
		call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 900, Condition(function B7O))
		call ForGroup(g, function B6O)
		call DeallocateGroup(g)
	endif
	call SetPlayerAbilityAvailable(p,'A1JT', b)
	call SetPlayerAbilityAvailable(p,'A1K6', b)
	call SetPlayerAbilityAvailable(p,'A1JU', b)
	call SetPlayerAbilityAvailable(p,'A1K7', b)
	call SetPlayerAbilityAvailable(p,'A1JV', b)
	call SetPlayerAbilityAvailable(p,'A1K8', b)
	call SetPlayerAbilityAvailable(p,'A1JC', b)
	call SetPlayerAbilityAvailable(p,'A1K9', b)
	call SetPlayerAbilityAvailable(p,'A1JF', b)
	call SetPlayerAbilityAvailable(p,'A1KB', b)
	call SetPlayerAbilityAvailable(p,'A1JG', b)
	call SetPlayerAbilityAvailable(p,'A1KC', b)
	call SetPlayerAbilityAvailable(p,'A1JH', b)
	call SetPlayerAbilityAvailable(p,'A1KD', b)
	call SetPlayerAbilityAvailable(p,'A1JI', b)
	call SetPlayerAbilityAvailable(p,'A1K5', b)
	call SetPlayerAbilityAvailable(p,'A1JJ', b)
	call SetPlayerAbilityAvailable(p,'A1KH', b)
	call SetPlayerAbilityAvailable(p,'A1JL', b)
	call SetPlayerAbilityAvailable(p,'A1K4', b)
	call SetPlayerAbilityAvailable(p,'A1JM', b)
	call SetPlayerAbilityAvailable(p,'A1KI', b)
	call SetPlayerAbilityAvailable(p,'A1JN', b)
	call SetPlayerAbilityAvailable(p,'A1KJ', b)
	call SetPlayerAbilityAvailable(p,'A1JQ', b)
	call SetPlayerAbilityAvailable(p,'A1KM', b)
	call SetPlayerAbilityAvailable(p,'A1JR', b)
	call SetPlayerAbilityAvailable(p,'A1KN', b)
	call SetPlayerAbilityAvailable(p,'A1JX', b)
	call SetPlayerAbilityAvailable(p,'A1K0', b)
	call SetPlayerAbilityAvailable(p,'A1JY', b)
	call SetPlayerAbilityAvailable(p,'A1K3', b)
endfunction
function HidePlayerBreak takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	call KillUnit(LoadUnitHandle(HY, GetHandleId(p),'brek'))
	call SaveUnitHandle(HY, GetHandleId(p),'brek', CreateUnit(p,'e00L', 0, 0, 0))
	call ShowUnit(LoadUnitHandle(HY, GetHandleId(p),'brek'), false)
	call PauseUnit(LoadUnitHandle(HY, GetHandleId(p),'brek'), true)
endfunction
function ShowPlayerBreak takes unit u returns nothing
	local player p = GetOwningPlayer(u)
	call KillUnit(LoadUnitHandle(HY, GetHandleId(p),'brek'))
endfunction
function DisablePlayerBreak takes unit u returns nothing
	call B9O(u, GetOwningPlayer(u), true)
	call UnitRemoveAbility(u,'A36D')
	call UnitRemoveAbility(u,'B36D')
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call HidePlayerBreak(u)
	endif
endfunction
function EnablePlayerBreak takes unit u returns nothing
	call B9O(u, GetOwningPlayer(u), false)
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call ShowPlayerBreak(u)
	endif
endfunction
function CRO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer c = LoadInteger(HY, h, 0)
	if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		if c <= 1 then
			call RemoveSavedHandle(HY, GetHandleId(u),'BREK')
			call FlushChildHashtable(HY, h)
			call DisableTrigger(t)
			call DestroyTrigger(t)
			call DisablePlayerBreak(u)
		else
			call SaveInteger(HY, h, 0, c -1)
		endif
	else
		call RemoveSavedHandle(HY, GetHandleId(u),'BREK')
		call FlushChildHashtable(HY, h)
		call DisableTrigger(t)
		call DestroyTrigger(t)
		call DisablePlayerBreak(u)
	endif
	set t = null
	return false
endfunction
function CIO takes unit u, real time returns nothing
	local trigger t
	local integer h
	local integer hu = GetHandleId(u)
	if HaveSavedHandle(HY, hu,'BREK') then
		set t = LoadTriggerHandle(HY, hu,'BREK')
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, time, false)
		call SaveInteger(HY, h, 0, LoadInteger(HY, h, 0) + 1)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call SaveTriggerHandle(HY, hu,'BREK', t)
		call TriggerRegisterTimerEvent(t, time, false)
		call TriggerRegisterDeathEvent(t, u)
		call SaveInteger(HY, h, 0, 1)
		call SaveUnitHandle(HY, h, 0, u)
		call UnitAddPermanentAbility(u,'A36D')
		call TriggerAddCondition(t, Condition(function CRO))
		call EnablePlayerBreak(u)
	endif
	set t = null
endfunction
