function UnitAddAbilityTimedEx_RemoveFix takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 17)
	local integer CAX = LoadInteger(HY, h, 60)
	local integer T0V = LoadInteger(HY, h, 59)
	call UnitRemoveAbility(u, T0V)
	if UnitRemoveAbility(u, CAX) or GetUnitAbilityLevel(u, CAX) == 0 then
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), 0 -T0V)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set u = null
	return false
endfunction
function CBX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 17)
	local integer T0V = LoadInteger(HY, h, 59)
	local integer CAX = LoadInteger(HY, h, 60)
	local timer tt = LoadTimerHandle(HY, h, 10)
	call SaveBoolean(HY, h, 0, true)
	call UnitRemoveAbility(u, CAX)
	call UnitRemoveAbility(u, T0V)
	if GetUnitAbilityLevel(u, T0V) == 0 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		call DestroyTimer(tt)
		call RemoveSavedHandle(ObjectHashTable, GetHandleId(u), 0 -T0V)
	else
		call TimerStart(tt, 1, true, null)
	endif
	set u = null
	set t = null
	return false
endfunction

// 添加技能 多用于龙卷风减速光环 携带buffId在timeout后一起删除
// 龙卷风减速光环设置等级有滞后，因此不应该多用
function UnitAddAbilityToTimed takes unit u, integer abilityId, integer level, real timeout, integer buffId returns nothing
	local trigger t
	local integer h
	local real lastRemaining
	//local real ndur = GetGameTime() + timeout
	local timer tt
	if not UnitAlive(u) then
		return
	endif
	if HaveSavedHandle(ObjectHashTable, GetHandleId(u), 0 -abilityId) then
		set t = LoadTriggerHandle(ObjectHashTable, GetHandleId(u), 0 -abilityId)
		set h = GetHandleId(t)
		set tt = LoadTimerHandle(HY, h, 10)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		set tt = CreateTimer()
		call FlushChildHashtable(HY, h)
		call SaveUnitHandle(HY, h, 17, u)
		call SaveInteger(HY, h, 59, abilityId)
		call SaveInteger(HY, h, 60, buffId)
		call SaveReal(HY, h, 0, 0)
		call TriggerRegisterDeathEvent(t, u)
		call SaveTimerHandle(HY, h, 10, tt)
		call TriggerRegisterTimerExpireEvent(t, tt)
		call TriggerAddCondition(t, Condition(function CBX))
		call SaveTriggerHandle(ObjectHashTable, GetHandleId(u), 0 -abilityId, t)
	endif
	call RemoveSavedBoolean(HY, h, 0)
	set lastRemaining = TimerGetRemaining(tt)
	if lastRemaining < timeout then
		call TimerStart(tt, timeout, false, null)
	endif
	set t = null
	set tt = null
	call UnitAddPermanentAbilitySetLevel(u, abilityId, level)
endfunction
