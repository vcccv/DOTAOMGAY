function ItemRodOfAtosOnMissileHit takes nothing returns nothing
	local unit whichUnit  = TempUnit
	local unit targetUnit  = MissileHitTargetUnit
	local unit dummyCaster = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
	
	if UnitAlive(targetUnit) then
		call UnitAddAbility(dummyCaster,'A2K3')
		call IssueTargetOrderById(dummyCaster, 852171, targetUnit)
	endif

	set whichUnit  = null
	set targetUnit  = null
	set dummyCaster = null
endfunction

function ItemRodOfAtosOnMissileLaunch takes nothing returns nothing
	local unit whichUnit  = GetTriggerUnit()
	local unit targetUnit  = GetSpellTargetUnit()
	local integer h
	set h = GetHandleId(LaunchMissileDummyById(whichUnit, targetUnit, 'h999', "ItemRodOfAtosOnMissileHit", 1500, true, true))
	if h > 0 then
		set whichUnit = LoadUnitHandle(HY, h, 45)
		call MHUnit_SetModel(whichUnit, "Abilities\\Spells\\Undead\\DevourMagic\\DevourMagicBirthMissile.mdl", false)
		call SetUnitScale(whichUnit, 3., 3., 3.)
	endif
	//call EnableAttackEffectByTime(18, 8)
	set whichUnit = null
	set targetUnit = null
endfunction

function ItemRodOfAtosOnSpellEffect takes nothing returns nothing
	if GetSpellAbilityId()=='A2EA' and not UnitHasSpellShield(GetSpellTargetUnit()) then
		call ItemRodOfAtosOnMissileLaunch()
	endif
endfunction
