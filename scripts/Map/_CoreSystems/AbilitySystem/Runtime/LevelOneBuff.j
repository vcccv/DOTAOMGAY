function WDV takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer buffId = LoadInteger(HY, h, 1)
	local unit u = LoadUnitHandle(HY, h, 0)
	call RemoveSavedHandle(HY, GetHandleId(u), buffId)
	call UnitRemoveAbility(u, LoadInteger(HY, h, 0))
	call UnitRemoveAbility(u, buffId)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set u = null
endfunction
function WHV takes unit u, integer buffId returns nothing
	if GetUnitAbilityLevel(u, buffId) == 0 and(IsUnitType(u, UNIT_TYPE_STRUCTURE) and GetUnitAbilityLevel(u, LoadInteger(HY, GetHandleId(LoadTimerHandle(HY, GetHandleId(u), buffId)), 0)) == 0) then
		return
	endif
	call TimerStart(LoadTimerHandle(HY, GetHandleId(u), buffId), .0, false, function WDV)
	call UnitRemoveAbility(u, buffId)
endfunction
function UnitAddAbilityLevel1ToTimed takes unit u, integer abilId, integer buffId, real dur returns nothing
	local timer   t = null
	local integer h
	set FK = false
	if GetUnitAbilityLevel(u, buffId) == 0 then
		set t = CreateTimer()
	else
		set t = LoadTimerHandle(HY, GetHandleId(u), buffId)
	endif
	set h = GetHandleId(t)
	if HaveSavedInteger(HY, h, 0) and LoadInteger(HY, h, 0) != abilId then
		call UnitRemoveAbility(u, LoadInteger(HY, h, 0))
	endif
	call SaveTimerHandle(HY, GetHandleId(u), buffId, t)
	call UnitAddPermanentAbility(u, abilId)
	set FK = true
	call SaveUnitHandle(HY, h, 0, u)
	call SaveInteger(HY, h, 0, abilId)
	call SaveInteger(HY, h, 1, buffId)
	if dur > 0 then
		call TimerStart(t, dur, false, function WDV)
	endif
	set t = null
endfunction
