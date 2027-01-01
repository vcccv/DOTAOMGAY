function DIO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	if GetTriggerEvalCount(t)> 40 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif (IsUnitMagicImmune(whichUnit) and IsUnitType(whichUnit, UNIT_TYPE_HERO)) then
		call UnitRemoveAbility(whichUnit,'Aetl')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set whichUnit = null
	set t = null
	return false
endfunction
function DAO takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local trigger t
	local integer h
	if IsUnitCourier(whichUnit) == false then
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call UnitAddAbilityToTimed(whichUnit,'Aetl', 1, 4, 0)
		call SetPlayerAbilityAvailableEx(GetOwningPlayer(whichUnit),'Aetl', false)
		call TriggerRegisterTimerEvent(t, .1, true)
		call TriggerAddCondition(t, Condition(function DIO))
		call SaveUnitHandle(HY, h, 2,(whichUnit))
	endif
	set whichUnit = null
	set t = null
endfunction
function HRE takes nothing returns nothing
	if GetSpellAbilityId()=='A1AC' and(IsUnitMagicImmune(GetTriggerUnit()) == false or IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) == false) then
		call DAO()
	endif
endfunction
