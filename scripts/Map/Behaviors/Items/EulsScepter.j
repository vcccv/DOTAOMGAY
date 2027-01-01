function FHO takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		call UnitDamageTargetEx(LoadUnitHandle(HY, h, 0), LoadUnitHandle(HY, h, 1), 1, 50)
	endif
	call DestroyTrigger(t)
	call FlushChildHashtable(HY, h)
	set t = null
endfunction
function FJO takes unit targetUnit, unit dummyUnit returns boolean
	if IssueTargetOrderById(dummyUnit, 852144, targetUnit) then
		// debug call SingleDebug("cyclone")
		return true
	elseif IssueTargetOrderById(dummyUnit, 852227, targetUnit) then
		// debug call SingleDebug("sleep")
		return true
	else
		call UnitShareVision(targetUnit, GetOwningPlayer(dummyUnit), true)
		if IssueTargetOrderById(dummyUnit, 852144, targetUnit) then
			// debug call SingleDebug("cyclone")
			call UnitShareVision(targetUnit, GetOwningPlayer(dummyUnit), false)
			return true
		elseif IssueTargetOrderById(dummyUnit, 852227, targetUnit) then
			// debug call SingleDebug("sleep")
			call UnitShareVision(targetUnit, GetOwningPlayer(dummyUnit), false)
			return true
		endif
		call UnitShareVision(targetUnit, GetOwningPlayer(dummyUnit), false)
	endif
	// debug call SingleDebug("none")
	return false
endfunction
function HME takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local unit dummyCaster
	local trigger t
	if GetSpellTargetItem() != null then
		set targetUnit = GetTriggerUnit()
	endif
	if not UnitHasSpellShield(GetSpellTargetUnit()) or IsPlayerAlly(GetOwningPlayer(whichUnit), GetOwningPlayer(targetUnit)) then
		set dummyCaster = CreateUnit(GetOwningPlayer(targetUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
		call UnitAddAbility(dummyCaster,'A13V')
		call UnitAddAbility(dummyCaster,'A3G5')
		call SaveUnitHandle(HY, GetHandleId(dummyCaster), 0, whichUnit)
		if FJO(targetUnit, dummyCaster) and IsPlayerEnemy(GetOwningPlayer(whichUnit), GetOwningPlayer(targetUnit)) then
			set t = CreateTrigger()
			call TriggerRegisterTimerEvent(t, 2.51, false)
			call TriggerRegisterDeathEvent(t, targetUnit)
			call TriggerAddCondition(t, Condition(function FHO))
			call SaveUnitHandle(HY, GetHandleId(t), 0, dummyCaster)
			call SaveUnitHandle(HY, GetHandleId(t), 1, targetUnit)
			set t = null
		endif
	endif
	set whichUnit = null
	set targetUnit = null
	set dummyCaster = null
endfunction
