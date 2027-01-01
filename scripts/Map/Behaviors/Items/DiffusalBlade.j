function B2O takes unit sourceUnit, unit targetUnit, real B3O returns nothing
	local real mp = GetUnitState(targetUnit, UNIT_STATE_MANA)
	set B3O = RMinBJ(mp, B3O)
	if mp > 0 and IsUnitMagicImmune(targetUnit) == false then
		call UnitDamageTargetEx(sourceUnit, targetUnit, 2, B3O)
		call SetUnitState(targetUnit, UNIT_STATE_MANA, mp -B3O)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Feedback\\ArcaneTowerAttack.mdl", targetUnit, "origin"))
	endif
endfunction
function B4O takes unit sourceUnit, unit targetUnit returns nothing	//净魂之刃
	if IsUnitIllusion(sourceUnit) and IsUnitType(sourceUnit, UNIT_TYPE_MELEE_ATTACKER) == false then	//必须为远程、幻象
		call B2O(sourceUnit, targetUnit, 12)	//远程12点
	else
		call B2O(sourceUnit, targetUnit, 25)	//近战25点
	endif
endfunction

function HOE takes nothing returns nothing
	local unit d
	if GetSpellTargetItem() != null then
		set d = CreateUnit(GetOwningPlayer(GetTriggerUnit()),'e00E', GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 0)
		call UnitAddAbility(d,'AIpg')
		call IssueTargetOrderById(d, 852111, GetTriggerUnit())
		call UnitDispelBuffs(d, false)
		set d = null
	endif
endfunction
