function CraniumBasherWrapper takes nothing returns nothing
	local unit u = GetAttacker()
	local integer probability = 25
	local integer id = GetPlayerId(GetOwningPlayer(GetAttacker()))
	local integer h = GetHandleId(u)
	local real time =(GetGameTime())
	local real I0O =(LoadReal(HY, h,101))
	local boolean I1O =(LoadBoolean(HY, h, 99))
	local boolean I2O =(LoadBoolean(HY, h, 100))
	local boolean I3O = time < I0O
	local boolean I4O = false
	if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) == false then
		set probability = 10
	endif
	if GetUnitPseudoRandom(u,'BASH', probability) then
		set I4O = true
	endif
	if GetUnitAbilityLevel(u,'A340')> 0 or GetUnitAbilityLevel(u,'A0JJ')> 0 or GetUnitAbilityLevel(u,'A081')> 0 or GetUnitAbilityLevel(u,'A0G5')> 0 or GetUnitAbilityLevel(u,'A09E')> 0 then
		call UnitRemoveAbility(u,'A174')
		set u = null
		return
	endif
	if I1O and I3O == false and I2O == false then
		call SaveReal(HY, h,101,((time + 2.3)* 1.))
		if I4O == false then
			call SaveBoolean(HY, h, 100,(true))
		endif
	elseif I3O or I2O then
		call UnitRemoveAbility(u,'A174')
		call SaveBoolean(HY, h, 99,(false))
		call SaveBoolean(HY, h, 100,(false))
	endif
	if I4O then
		call UnitAddPermanentAbility(u,'A174')
		call UnitMakeAbilityPermanent(u, true,'A175')
		call SaveBoolean(HY, h, 99,(true))
	endif
	set u = null
endfunction

function AbyssalBlade_Overwhelm takes nothing returns nothing
	// 大晕锤
	if GetSpellAbilityId()=='A2K7' and not UnitHasSpellShield(GetSpellTargetUnit()) then
		call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\LevelerStunFX.mdx", GetSpellTargetUnit(), "head"))
	endif
endfunction
