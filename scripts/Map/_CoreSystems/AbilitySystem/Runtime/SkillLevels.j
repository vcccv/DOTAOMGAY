function IsSpellingMorph takes nothing returns boolean //变身技能
	local integer id = GetSpellAbilityId()
	if id =='QM00' or id =='QM01' or id =='QB0K' or id =='QM02' or id =='QM03' or id =='QM04' or id =='A1RI' or id =='A332' then
		return true
	endif
	return false
endfunction
function WSV takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer abilId = LoadInteger(ObjectHashTable, h, 0)
	local unit u = LoadUnitHandle(ObjectHashTable, h, 0)
	local integer abilLevel = GetUnitAbilityLevel(u, LoadInteger(ObjectHashTable, h, 2))
	local boolean b = UnitRemoveAbility(u, LoadInteger(ObjectHashTable, h, 1)) == false
	local integer playerIndex = GetPlayerId(GetOwningPlayer(u))
	if abilId =='A065' and HeroSkill_BaseId[PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + 6]]=='A065' then
		set abilLevel = IP[GetPlayerId(GetOwningPlayer(u))* 2 + 2]
	endif
	set FK = false
	call UnitAddAbility(u, abilId)
	if GetUnitAbilityLevel(u, abilId) == 0 or b then
		if b then
			call UnitRemoveAbility(u, abilId)
			set abilId = LoadInteger(ObjectHashTable, h, 3)
			call UnitAddAbility(u, abilId)
		else
			set abilId = LoadInteger(ObjectHashTable, h, 3)
		endif
		call UnitRemoveAbility(u, LoadInteger(ObjectHashTable, h, 4))
		set abilLevel = GetUnitAbilityLevel(u, LoadInteger(ObjectHashTable, h, 5))
	endif
	call UnitMakeAbilityPermanent(u, true, abilId)
	call UnitSetAbilityLevelWhenAlive(u, abilId, abilLevel)
	set FK = true
	if LoadBoolean(ObjectHashTable, h, 0) then
		call SaveBoolean(ObjectHashTable, GetHandleId(u), abilId, LoadBoolean(ObjectHashTable, abilId, 1))
	endif
	call DestroyTimerAndFlushHT_P(t)
	set t = null
	set u = null
endfunction
function WYV takes unit u, integer abilId, integer abilLevel returns nothing
	local unit d = CreateUnit(Player( 14),'e00E', 0, 0, 0)
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local integer WZV = LoadInteger(ObjectHashTable, abilId, 0)
	local integer dummyUnit = LoadInteger(ObjectHashTable, abilId, 1)
	local integer W0V = GetHandleId(u)
	call SaveUnitHandle(ObjectHashTable, h, 0, u)
	call SaveInteger(ObjectHashTable, h, 0, abilId)
	call SaveInteger(ObjectHashTable, h, 1, WZV)
	call SaveInteger(ObjectHashTable, h, 2, dummyUnit)
	call SaveInteger(ObjectHashTable, h, 3, LoadInteger(ObjectHashTable, dummyUnit, 2))
	call SaveInteger(ObjectHashTable, h, 4, LoadInteger(ObjectHashTable, abilId, 2))
	call SaveInteger(ObjectHashTable, h, 5, LoadInteger(ObjectHashTable, abilId, 3))
	set FK = false
	call UnitRemoveAbility(u, abilId)
	call UnitAddAbility(u, WZV)
	call UnitSetAbilityLevelWhenAlive(u, WZV, abilLevel)
	call UnitMakeAbilityPermanent(u, true, WZV)
	call SaveTimerHandle(ObjectHashTable, W0V, abilId, t)
	if LoadBoolean(ObjectHashTable, abilId, 0) then
		call SaveBoolean(ObjectHashTable, h, 0, true)
		call SaveBoolean(ObjectHashTable, W0V, abilId, LoadBoolean(ObjectHashTable, abilId, 1) == false)
	endif
	call UnitAddAbility(u,'A04R')
	call UnitAddAbility(d,'A502')
	call IssueTargetOrderById(d, 852248, u)
	call UnitRemoveAbility(u,'A04R')
	set FK = true
	call TimerStart(t, LoadReal(ObjectHashTable, abilId, abilLevel), false, function WSV)
	set d = null
	set t = null
endfunction
function W1V takes unit u, integer abilId, integer abilLevel returns nothing
	local integer W2V = LoadInteger(ObjectHashTable, abilId, 0)
	if abilLevel == 1 then
		call UnitAddAbility(u, W2V)
		call UnitMakeAbilityPermanent(u, true, W2V)
		return
	endif
	call UnitSetAbilityLevelWhenAlive(u, W2V, abilLevel)
	call UnitSetAbilityLevelWhenAlive(u, LoadInteger(ObjectHashTable, abilId, 1), abilLevel)
	call UnitSetAbilityLevelWhenAlive(u, LoadInteger(ObjectHashTable, abilId, 2), abilLevel)
endfunction
