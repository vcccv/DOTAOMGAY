function FogModifierTimedForPlayerOnExpired takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local fogmodifier f =(LoadFogModifierHandle(HY, h, 42))
	call FogModifierStop(f)
	call DestroyFogModifier(f)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set f = null
	return false
endfunction
function CreateFogModifierTimedForPlayer takes player p, real timeout, real x, real y, real radius returns nothing
	local trigger t = CreateTrigger()
	local fogmodifier fm = CreateFogModifierRadius(p, FOG_OF_WAR_VISIBLE, x, y, radius, true, true)
	call FogModifierStart(fm)
	call SaveFogModifierHandle(HY,(GetHandleId(t)), 42,(fm))
	call TriggerRegisterTimerEvent(t, timeout, false)
	call TriggerAddCondition(t, Condition(function FogModifierTimedForPlayerOnExpired))
	set fm = null
	set t = null
endfunction

function BVX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local fogmodifier fm =(LoadFogModifierHandle(HY, h, 42))
	call FogModifierStop(fm)
	call DestroyFogModifier(fm)
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
	set fm = null
endfunction
function BEX takes fogmodifier fm, real EHX returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call FogModifierStart(fm)
	call SaveFogModifierHandle(HY, h, 42, fm)
	call TimerStart(t, EHX, false, function BVX)
	set t = null
endfunction

function GDX takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer buffId = LoadInteger(HY, h, 0)
	local player p = LoadPlayerHandle(HY, h, 1)
	local boolean GGX = LoadBoolean(HY, h,'0NEW')
	local player np = LoadPlayerHandle(HY, h,'0NEW')
	local unit dummyUnit = LoadUnitHandle(HY, h,'DUMM')
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call RemoveUnit(dummyUnit)
		call UnitShareVision(u, p, false)
		call FlushChildHashtable(HY, h)
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), buffId)
		call DestroyTrigger(t)
	else
		if GetUnitAbilityLevel(u, buffId)> 0 then
			if GGX then
				call UnitShareVision(u, p, false)
				call SetUnitOwner(dummyUnit, np, false)
				set p = np
				call SavePlayerHandle(HY, h, 0, p)
				call SaveBoolean(HY, h,'0NEW', false)
			endif
			if GetUnitAbilityLevel(u,'A1HX') == 0 then
				call UnitShareVision(u, p, true)
				call SetUnitPosition(dummyUnit, GetUnitX(u), GetUnitY(u))
			else
				call UnitShareVision(u, p, false)
			endif
		else
			call RemoveUnit(dummyUnit)
			call UnitShareVision(u, p, false)
			call FlushChildHashtable(HY, h)
			call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), buffId)
			call DestroyTrigger(t)
		endif
	endif
	set t = null
	set u = null
	set dummyUnit = null
endfunction
function GHX takes unit u, unit GJX, integer GKX returns nothing
	local trigger t = LoadTriggerHandle(ObjectHashTable, GetHandleId(u), GKX)
	local integer hu = GetHandleId(u)
	local integer h
	local unit dummyUnit
	if t == null then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call TriggerRegisterTimerEvent(t, .02, true)
		call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DEATH)
		call TriggerAddCondition(t, Condition(function GDX))
		call SaveUnitHandle(HY, h, 0, u)
		call SavePlayerHandle(HY, h, 1, GetOwningPlayer(GJX))
		call SaveInteger(HY, h, 0, GKX)
		call SaveTriggerHandle(ObjectHashTable, hu, GKX, t)
		set dummyUnit = CreateUnit(GetOwningPlayer(GJX),'hFFD', GetUnitX(u), GetUnitY(u), 0)
		call SaveUnitHandle(HY, h,'DUMM', dummyUnit)
		call UnitAddAbility(dummyUnit,'A30X')
		set dummyUnit = null
	else
		set h = GetHandleId(t)
		if IsPlayerEnemy(GetOwningPlayer(GJX), LoadPlayerHandle(HY, h, 1)) then
			call SaveBoolean(HY, h,'0NEW', true)
			call SavePlayerHandle(HY, h,'0NEW', GetOwningPlayer(GJX))
		endif
	endif
	set t = null
endfunction
