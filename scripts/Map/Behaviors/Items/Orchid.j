function BQO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit targetUnit = LoadUnitHandle(HY, h, 30)
	local real damage =(LoadReal(HY, h, 20))
	local integer id = LoadInteger(HY, h, 10)
	local integer bid
	local real damageBonus
	if id == 'A3TP' then
		set bid = 'A4TP'
	else
		set bid = 'B031'
	endif
	if GetTriggerEventId() != EVENT_UNIT_DAMAGED or GetUnitAbilityLevel(GetTriggerUnit(), bid) == 0 then
		call DestroyEffect((LoadEffectHandle(HY, h, 32)))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, damage)
		if damage > 0 then
			call CommonTextTag("+" + I2S(R2I(damage)), 1, targetUnit, .023, 255, 0, 0, 216)
		endif
	elseif GetEventDamage() > 1 then
		if GetUnitAbilityLevel(GetTriggerUnit(), 'A4TP') > 0 and EXGetEventDamageData(1) != 0 and EXGetEventDamageData(4) == 4 then
			set damageBonus = GetEventDamage() * 0.45
			call UnitDamageTargetEx(whichUnit, targetUnit, 2, damageBonus)
			call CommonTextTag(I2S(R2I(damageBonus)) + "!", 1, targetUnit, .025, 100, 200, 255, 255)
		endif
		if FK then
			call SaveReal(HY, h, 20, damage + GetEventDamage()* .3)
		endif
	endif
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function BTO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer id = LoadInteger(HY, h, 10)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveUnitHandle(HY, h, 30,(targetUnit))
	call SaveInteger(HY, h, 10, id)
	call SaveEffectHandle(HY, h, 32,(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Silence\\SilenceTarget.mdl", targetUnit, "overhead")))
	call SaveReal(HY, h, 20, 0)
	call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
	call TriggerRegisterTimerEvent(t, 5, false)
	call TriggerAddCondition(t, Condition(function BQO))
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function BUO takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, 0, false)
	call TriggerAddCondition(t, Condition(function BTO))
	call SaveInteger(HY, h, 10, GetSpellAbilityId())
	call SaveUnitHandle(HY, h, 17,(GetSpellTargetUnit()))
	call SaveUnitHandle(HY, h, 2,(GetTriggerUnit()))
	set t = null
endfunction
function G1E takes nothing returns nothing
	if (GetSpellAbilityId()=='A0FD' or GetSpellAbilityId()=='A3TP') and not UnitHasSpellShield(GetSpellTargetUnit()) then
		call BUO()
	endif
endfunction
