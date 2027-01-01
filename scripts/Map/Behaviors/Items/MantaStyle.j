function DLO takes nothing returns nothing//分身斧分身技能
	local unit u = GetTriggerUnit()
	call SaveBoolean(HY,(GetHandleId(u)), 129,(true))
	set u = null
endfunction
function ItemMantaImageOnSpellEffect takes nothing returns nothing
	local unit 	  whichUnit 	= GetTriggerUnit()
	local integer level			= GetUnitAbilityLevel(whichUnit, GetSpellAbilityId())
	local integer max
	local real    damageDealt
	local real    damageTaken
	local integer buffId
	local real 	  dur
	local real 	  delay
	local string  specialArt
	local string  missileArt
	local real 	  missileSpeed
	local real 	  rng
	local real 	  area

	set max		     = 2
	set damageDealt  = 0.33
	set damageTaken  = 3.00
	set buffId       = 'BImi'
	set dur			 = 14.
	set delay		 = 0.1
	set missileSpeed = 1000
	set rng		     = 128.
	set area		 = 1000.
	set specialArt   = "Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageCaster.mdl"
 	set missileArt   = "Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageMissile.mdl"
	if not IsUnitType(whichUnit, UNIT_TYPE_MELEE_ATTACKER) then
		set damageDealt = 0.28
		set damageTaken = 4.00
		call SetUnitAbilityLevelCooldown(whichUnit, GetSpellAbility(), level, 50.)
	else
		call SetUnitAbilityLevelCooldown(whichUnit, GetSpellAbility(), level, 35.)
	endif

	call UnitMirrorImage(whichUnit, max, damageDealt, damageTaken, buffId, dur, delay, specialArt, missileArt, missileSpeed, rng, area)
	//if UnitHasSpellShield() then
	//	call DLO()
	//endif
	set whichUnit = null
endfunction
