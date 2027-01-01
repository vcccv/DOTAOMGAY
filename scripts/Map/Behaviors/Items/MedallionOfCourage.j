function FXO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 2)
	local unit targetUnit = LoadUnitHandle(HY, h, 17)
	call UnitRemoveAbility(whichUnit,'A1ZJ')
	call UnitRemoveAbility(targetUnit, LoadInteger(HY, h, 0))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set whichUnit = null
	set targetUnit = null
endfunction
function HSE takes nothing returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local unit u = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	call TimerStart(t, 7, false, function FXO)
	call SaveUnitHandle(HY, h, 2, u)
	call SaveUnitHandle(HY, h, 17, targetUnit)
	call UnitAddPermanentAbility(u,'A1ZJ')
	if IsUnitEnemy(u, GetOwningPlayer(targetUnit)) then
		call UnitAddPermanentAbility(targetUnit,'A1ZJ')
		call SaveInteger(HY, h, 0,'A1ZJ')
		if targetUnit == Roshan then
			call SetUnitAbilityLevel(targetUnit,'A1ZJ', 2)
		endif
	else
		call UnitAddPermanentAbility(targetUnit,'A44N')
		call SaveInteger(HY, h, 0,'A44N')
	endif
	set t = null
	set u = null
	set targetUnit = null
endfunction
