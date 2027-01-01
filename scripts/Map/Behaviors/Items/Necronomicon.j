function I5O takes unit u returns unit
	if IsUnitType(u, UNIT_TYPE_HERO) or not IsUnitWard(u) then
		return u
	else
		return PlayerHeroes[GetPlayerId(GetOwningPlayer(u))]
	endif
endfunction
function I6O takes unit killingUnit, unit triggerUnit returns nothing
	local integer id = GetUnitTypeId(triggerUnit)
	local integer i
	local real damageValue = 0
	local group g
	local unit u
	if (id =='n00J' or id =='n00A' or id =='n006') then
		set i = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(triggerUnit))],'A0A8')
		if i > 0 or(IsUnitType(killingUnit, UNIT_TYPE_STRUCTURE) == false and IsUnitEnemy(triggerUnit, GetOwningPlayer(killingUnit))) then
			if id =='n00J' then
				set damageValue = 400
			elseif id =='n00A' then
				set damageValue = 500
			elseif id =='n006' then
				set damageValue = 600
			endif
			if i > 0 then
				set g = AllocationGroup(22)
				set TempUnit = triggerUnit
				call GroupEnumUnitsInArea(g, GetUnitX(triggerUnit), GetUnitY(triggerUnit), 300, Condition(function FilterLivingEnemyNonStructureNonWard))
				if IsUnitType(killingUnit, UNIT_TYPE_STRUCTURE) == false and IsUnitEnemy(triggerUnit, GetOwningPlayer(killingUnit)) then
					call GroupAddUnit(g, killingUnit)
				endif
				loop
					set u = FirstOfGroup(g)
				exitwhen u == null
					call UnitDamageTargetEx(triggerUnit, u, 3, damageValue)
					call CHX("CLPB", triggerUnit, u, 1, 1, 1, 1, .5)
					call GroupRemoveUnit(g, u)
				endloop
				call DeallocateGroup(g)
				call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\NightElf\\BattleRoar\\RoarCaster.mdl", GetUnitX(triggerUnit), GetUnitY(triggerUnit)))
			else
				call UnitDamageTargetEx(triggerUnit, I5O(killingUnit), 3, damageValue)
				call CHX("CLPB", triggerUnit, I5O(killingUnit), 1, 1, 1, 1, .5)
			endif
		endif
	endif
endfunction

function BAO takes unit u returns boolean
	local integer i = GetUnitTypeId(u)
	return i =='n00H' or i =='n00G' or i =='n00K' or i =='n00J' or i =='n00A' or i =='n006'
endfunction
function BNO takes nothing returns boolean
	if BAO(GetFilterUnit()) then
		if LoadInteger(OtherHashTable2, 0, 0) == LoadInteger(HY, GetHandleId(GetFilterUnit()), 784) then
			call KillUnit(GetFilterUnit())
		endif
	endif
	return false
endfunction
function GUE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local unit BBO
	local unit BCO
	local integer BDO
	local integer BFO
	local group g = AllocationGroup(25)
	local real a = GetUnitFacing(whichUnit)* bj_DEGTORAD
	local real x1 = GetUnitX(whichUnit) + 50 * Cos(a)
	local real y1 = GetUnitY(whichUnit) + 50 * Sin(a)
	local real x2 = GetUnitX(whichUnit) + 50 * Cos(a)
	local real y2 = GetUnitY(whichUnit) + 50 * Sin(a)
	local integer i = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetTriggerPlayer())],'A0A8')
	if GetSpellAbilityId()=='A0HB' then
		set BDO ='n00H'
		set BFO ='n00J'
	elseif GetSpellAbilityId()=='A0D3' then
		set BDO ='n00G'
		set BFO ='n00A'
	elseif GetSpellAbilityId()=='A0DF' then
		set BDO ='n00K'
		set BFO ='n006'
	endif
	call SaveInteger(OtherHashTable2, 0, 0, GetHandleId(whichUnit))
	call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(GetTriggerUnit()), Condition(function BNO))
	call DeallocateGroup(g)
	set BBO = CreateUnit(GetOwningPlayer(whichUnit), BDO, x1, y1, GetUnitFacing(whichUnit))
	call SaveInteger(HY, GetHandleId(BBO), 784, GetHandleId(whichUnit))
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl", BBO, "origin"))
	call UnitApplyTimedLife(BBO,'BTLF', 40)
	set BCO = CreateUnit(GetOwningPlayer(whichUnit), BFO, x2, y2, GetUnitFacing(whichUnit))
	call SaveInteger(HY, GetHandleId(BCO), 784, GetHandleId(whichUnit))
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl", BCO, "origin"))
	call UnitApplyTimedLife(BCO,'BTLF', 40)
	if i > 0 then
		call UnitAddPermanentAbility(BBO,'A43C')
		call UnitAddStateBonus(BBO, 20 + 10* i, UNIT_BONUS_ATTACK_SPEED)
		call UnitAddStateBonus(BCO, 20 + 10* i, UNIT_BONUS_ATTACK_SPEED)
	endif
	set g = null
	set BBO = null
	set BCO = null
	set whichUnit = null
endfunction
