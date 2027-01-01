function LaunchMissileByUnitDummyOnUpdate takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit 	  targetUnit
	local unit 	  whichUnit
	local real 	  speed
	local unit 	  missileDummy
	local real 	  x
	local real 	  y
	local real 	  tx
	local real 	  ty
	local real 	  vel
	local real 	  angle
	local real 	  targetX
	local real 	  targetY
	if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
		if IsDodgeableAbilityId(GetSpellAbilityId()) then
			call SaveBoolean(HY, h,-1, true)
			call SaveReal(HY, h,-1, GetUnitX(GetTriggerUnit()))
			call SaveReal(HY, h,-2, GetUnitY(GetTriggerUnit()))
		endif
	else
		set targetUnit = LoadUnitHandle(HY, h, 30)
		set whichUnit = LoadUnitHandle(HY, h, 43)
		set speed =(LoadReal(HY, h, 44))
		set missileDummy =(LoadUnitHandle(HY, h, 45))
		set x = GetUnitX(missileDummy)
		set y = GetUnitY(missileDummy)
		set tx = GetUnitX(targetUnit)
		set ty = GetUnitY(targetUnit)
		set vel = speed * .03
		if (LoadBoolean(HY, h,-1)) then
			set tx = LoadReal(HY, h,-1)
			set ty = LoadReal(HY, h,-2)
		endif
		set angle = AngleBetweenXY(x, y, tx, ty)
		set targetX = x + vel * Cos(angle * bj_DEGTORAD)
		set targetY = y + vel * Sin(angle * bj_DEGTORAD)
		call SetUnitX(missileDummy, targetX)
		call SetUnitY(missileDummy, targetY)
		call EXSetUnitFacing(missileDummy, angle)
		if IsUnitDeath(targetUnit) and LoadBoolean(HY, h, 'a') then
			call KillUnit(missileDummy)
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		elseif GetDistanceBetween(tx, ty, targetX, targetY)<= vel then
			call KillUnit(missileDummy)
			set TempUnit = whichUnit
			set MissileHitTargetUnit = targetUnit
			if LoadBoolean(HY, h,-1) == false then
				if HaveSavedString(HY, h, 46) then
					call ExecuteFunc(LoadStr(HY, h, 46))
				endif
			endif
			call FlushChildHashtable(HY, h)
			call DestroyTrigger(t)
		endif
	endif
	set t = null
	set targetUnit = null
	set whichUnit = null
	set missileDummy = null
	return false
endfunction

function LaunchMissileDummyById takes unit whichUnit, unit targetUnit, integer unitTypeId, string callback, real speed, boolean canDodge, boolean checkAlive returns trigger
	local trigger t      = CreateTrigger()
	local integer h      = GetHandleId(t)
	local real    sx     = GetUnitX(whichUnit)
	local real    sy     = GetUnitY(whichUnit)
	local real    facing = GetUnitFacing(whichUnit)
	call TriggerRegisterTimerEvent(t, .03, true)
	call TriggerAddCondition(t, Condition(function LaunchMissileByUnitDummyOnUpdate))
	call SaveReal(HY, h, 44,((speed)* 1.))
	call SaveUnitHandle(HY, h, 30,((targetUnit)))
	call SaveStr(HY, h, 46,(callback))
	call SaveUnitHandle(HY, h, 43,((whichUnit)))
	call SaveBoolean(HY, h,-1, false)
	call SaveBoolean(HY, h, 'a', checkAlive)
	if canDodge then
		call SaveReal(HY, h,-1, 0)
		call SaveReal(HY, h,-2, 0)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_SPELL_EFFECT)
	endif
	if IsUnitOwnedByPlayer(whichUnit, NeutralCreepPlayer) then
		call SaveUnitHandle(HY, h, 45,(CreateUnit(GetOwningPlayer(whichUnit), unitTypeId, sx, sy, facing)))
	else
		call SaveUnitHandle(HY, h, 45,(CreateUnit(GetOwningPlayer(targetUnit), unitTypeId, sx, sy, facing)))
	endif
	set TempTrigger = t
	set t = null
	return TempTrigger
endfunction

function LaunchMissileDummyByUnit takes unit whichUnit, unit targetUnit, unit missileUnit, string callback, real speed, boolean canDodge, boolean checkAlive returns trigger
	local trigger t   = CreateTrigger()
	local integer h   = GetHandleId(t)
	local real    sx  = GetUnitX(whichUnit)
	local real    sy  = GetUnitY(whichUnit)
	local real    facing = GetUnitFacing(whichUnit)
	call TriggerRegisterTimerEvent(t, .03, true)
	call TriggerAddCondition(t, Condition(function LaunchMissileByUnitDummyOnUpdate))
	call SaveReal(HY, h, 44,((speed)* 1.))
	call SaveUnitHandle(HY, h, 30,((targetUnit)))
	call SaveStr(HY, h, 46,(callback))
	call SaveUnitHandle(HY, h, 43,((whichUnit)))
	call SaveBoolean(HY, h,-1, false)
	call SaveBoolean(HY, h, 'a', checkAlive)
	if canDodge then
		call SaveReal(HY, h,-1, 0)
		call SaveReal(HY, h,-2, 0)
		call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_SPELL_EFFECT)
	endif
	call SaveUnitHandle(HY, h, 45,(missileUnit))
	set TempTrigger = t
	set t = null
	return TempTrigger
endfunction
