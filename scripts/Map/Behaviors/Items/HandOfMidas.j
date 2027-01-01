function FDO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit targetUnit =(LoadUnitHandle(HY, h, 17))
	local integer level =(LoadInteger(HY, h, 34))
	if (GetTriggerEventId() == EVENT_UNIT_DEATH and GetKillingUnit() == whichUnit) or(GetTriggerEventId() == EVENT_UNIT_DAMAGED and GetUnitAbilityLevel(targetUnit,'B0ES')> 0) then
		call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", GetUnitX(targetUnit), GetUnitY(targetUnit)))
		if (IsUnitType(whichUnit, UNIT_TYPE_HERO)) then
			call AddHeroXPSimple(whichUnit, R2I(LoadInteger(SightDataHashTable, GetUnitTypeId(targetUnit), ExperienceHash)* 2.5), true)
		else
			call AddHeroXPSimple(PlayerHeroes[GetPlayerId(GetOwningPlayer(whichUnit))], R2I(LoadInteger(SightDataHashTable, GetUnitTypeId(targetUnit), ExperienceHash)* 2.5), true)
		endif
		call PlayerAddUnitUnreliableGold(GetOwningPlayer(whichUnit), targetUnit, 190)
		set PlayersReliableGold[GetPlayerId(GetOwningPlayer(whichUnit))] = PlayersReliableGold[GetPlayerId(GetOwningPlayer(whichUnit))] + 190
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		call KillUnit(targetUnit)
	endif
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function HQE takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetSpellTargetUnit()
	local integer level = GetUnitLevel(targetUnit)
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveUnitHandle(HY, h, 17,(targetUnit))
	call SaveInteger(HY, h, 34,(level))
	call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DEATH)
	call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
	call TriggerAddCondition(t, Condition(function FDO))
	set t = null
	set whichUnit = null
	set targetUnit = null
endfunction
