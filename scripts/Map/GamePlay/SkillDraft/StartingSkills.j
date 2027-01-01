function AddHeroSkills takes unit u, player p returns nothing
	local integer playerIndex = GetPlayerId(p)
	local integer xx = 0
	local integer QDX
	local integer QFX
	local integer id
	set xx = 1
	loop
		if PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]!= 0 then
			set QFX = PlayerSkillIndices[playerIndex * MAX_SKILL_SLOTS + xx]
			set id = HeroSkill_BaseId[QFX]
			set QDX = HeroSkill_Modify[QFX]
			call UnitAddPermanentAbility(u, QDX)
			call SetPlayerAbilityAvailable(p, QDX, false)
		endif
		set xx = xx + 1
	exitwhen xx > 4
	endloop
endfunction
function QGX takes integer id returns integer
	local integer k
	if id =='A343' then
		call PreloadAbilityById('A0Z6')
	endif
	if id =='A40B' then
		return 'A083'
	endif
	if id =='A0FU' then
		return 'QF00'
	endif
	if id ==ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID then
		return 'QF87'
	endif
	if id =='A0OO' then
		return 'A302'
	endif
	if id =='A0LV' then
		return 'A46A'
	endif
	if id =='Q0BK' then
		return 'QP29'
	endif
	if id =='QF88'then
		return 'A0VC'
	endif
	if id =='A46E' then
		return 'A46D'
	endif
	set k = GetPassiveSkillIndexByLearnedId(id)
	if k > 0 and PassiveSkill_Show[k]> 0 then
		return PassiveSkill_Show[k]
	endif
	return id
endfunction
