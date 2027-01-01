function NSO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local real YVX = LoadReal(HY, h, 0)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer c = LoadInteger(HY, h, 0)
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call UnitRemoveAbility(u,'A0PV')
		call UnitRemoveAbility(u,'B07L')
		call RemoveSavedHandle(HY, GetHandleId(u),'TNGO')
		call DestroyTrigger(t)
		call FlushChildHashtable(HY, h)
	else
		if c > 0 then
			call SaveInteger(HY, h, 0, c -1)
			call SetWidgetLife(u, GetWidgetLife(u) + YVX)
		else
			call UnitRemoveAbility(u,'A0PV')
			call UnitRemoveAbility(u,'B07L')
			call RemoveSavedHandle(HY, GetHandleId(u),'TNGO')
			call DestroyTrigger(t)
			call FlushChildHashtable(HY, h)
		endif
	endif
	set t = null
	set u = null
	return false
endfunction
function NTO takes real YVX returns nothing
	local trigger t
	local integer h
	local unit u = GetTriggerUnit()
	if HaveSavedHandle(HY, GetHandleId(u),'TNGO') then
		set t = LoadTriggerHandle(HY, GetHandleId(u),'TNGO')
		set h = GetHandleId(t)
	else
		set t = CreateTrigger()
		set h = GetHandleId(t)
		call SaveTriggerHandle(HY, GetHandleId(u),'TNGO', t)
		call SaveUnitHandle(HY, h, 0, u)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerRegisterTimerEvent(t, 0, false)
		call TriggerRegisterDeathEvent(t, u)
		call TriggerAddCondition(t, Condition(function NSO))
		call UnitAddPermanentAbility(u,'A0PV')
	endif
	call SaveReal(HY, h, 0, YVX * 1. / 16.)
	call SaveInteger(HY, h, 0, 16)
	set t = null
	set u = null
endfunction
function GSE takes nothing returns nothing
	if GetSpellTargetDestructable() != null then
		if GetDestructableTypeId(GetSpellTargetDestructable()) == 'B005' then
			call NTO(230)
		else
			call NTO(115)
		endif
	elseif GetSpellTargetUnit() != null then
		if IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(GetSpellTargetUnit())) and(IsUnitType(GetSpellTargetUnit(), UNIT_TYPE_HERO) or IsUnitSpiritBear(GetSpellTargetUnit())) then
			call UnitAddItemById(GetSpellTargetUnit(), ItemPowerUpId[Item_BorrowedAncientTangoOfEssifation])
		elseif IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetSpellTargetUnit())) and(GetUnitTypeId(GetSpellTargetUnit())=='oeye' or GetUnitTypeId(GetSpellTargetUnit())=='o004') then
			call NTO(230)
			call IOX(GetTriggerUnit(), GetSpellTargetUnit(), 2, 500, .0)
		else
			call CreateItem(ItemPowerUpId[Item_BorrowedAncientTangoOfEssifation], GetUnitX(GetSpellTargetUnit()), GetUnitY(GetSpellTargetUnit()))
		endif
	endif
endfunction
