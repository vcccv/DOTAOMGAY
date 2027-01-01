function W2E takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer k = LoadInteger(HY, h, 0)
	local integer level = LoadInteger(HY, h, 1)
	if UnitAlive(u) then
		if GetUnitAbilityLevel(u, PassiveSkill_Real[k])< level then
			call SetUnitAbilityLevel(u, PassiveSkill_Real[k], level)
			call SetUnitAbilityLevel(u, PassiveSkill_Show[k], level)
		endif
		call FlushChildHashtable(HY, h)
		call PauseTimer(t)
		call DestroyTimer(t)
	endif
	set u = null
	set t = null
endfunction
function W3E takes unit u, integer k, integer level returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, u)
	call SaveInteger(HY, h, 0, k)
	call SaveInteger(HY, h, 1, level)
	call TimerStart(t, 1, true, function W2E)
	set t = null
endfunction
function W4E takes integer id returns nothing
	local unit u = GetTriggerUnit()
	local player p = GetOwningPlayer(u)
	local integer k = GetPassiveSkillIndexByLearnedId(id)
	local integer level
	if k > 0 then
		set level = GetUnitAbilityLevel(u, PassiveSkill_Learned[k])
		if level == 1 then
			call UnitAddPermanentAbility(u, PassiveSkill_SpellBook[k])
			call UnitMakeAbilityPermanent(u, true, PassiveSkill_Real[k])
			call UnitAddPermanentAbility(u, PassiveSkill_Show[k])
		else//如果单位死了 那不直接升级技能 而不是开个计时器循环检查单位是否存活
			if UnitAlive(u) then
				call SetUnitAbilityLevel(u, PassiveSkill_Real[k], level)
				call SetUnitAbilityLevel(u, PassiveSkill_Show[k], level)
				if PassiveSkill_Learned[k]=='Q0BK'then
					call SetUnitAbilityLevel(u,'A0BM', level)
				endif
			elseif not Mode__DeathMatch  then
				call W3E(u, k, level)
			endif
		endif
	endif
	set u = null
	set p = null
endfunction
// 黑夜猎手 和 麻痹之咬
function W5E takes nothing returns nothing
	local integer id = GetLearnedSkill()
	local unit u = GetTriggerUnit()
	local player p = GetOwningPlayer(u)
	local integer k = GetPassiveSkillIndexByLearnedId(id)
	local integer level
	if k > 0 then
		set level = GetUnitAbilityLevel(u, PassiveSkill_Learned[k])
		if level == 1 then
			if id !='A086' then
				call UnitAddPermanentAbility(u, PassiveSkill_SpellBook[k])
				call UnitMakeAbilityPermanent(u, true, PassiveSkill_Real[k])
				call UnitAddPermanentAbility(u, PassiveSkill_Show[k])
			endif
		elseif level > 0 then
			if id !='A086' then
				call UnitSetAbilityLevelWhenAlive(u, PassiveSkill_Real[k], level)
				call UnitSetAbilityLevelWhenAlive(u, PassiveSkill_Show[k], level)
				if PassiveSkill_Learned[k]=='Q0BK'then
					call UnitSetAbilityLevelWhenAlive(u,'A0BM', level)
				endif
			endif
		endif
	endif
	set u = null
endfunction
function W6E takes unit u, integer id returns nothing
	if id =='A1IQ' then
		if GetHeroLevel(u)> 4 and GetUnitAbilityLevel(u,'A524') == 0 then
			call UnitAddPermanentAbility(u,'A524')
		endif
		if GetHeroLevel(u)> 13 then
			call SetUnitAbilityLevel(u,'A524', 4)
		elseif GetHeroLevel(u)> 10 then
			call SetUnitAbilityLevel(u,'A524', 3)
		elseif GetHeroLevel(u)> 7 then
			call SetUnitAbilityLevel(u,'A524', 2)
		endif
	elseif id =='QB0G' or id =='A0AR' then
		if GetHeroLevel(u)> 13 then
			call SetUnitAbilityLevel(u,'A2AI', 4)
		elseif GetHeroLevel(u)> 10 then
			call SetUnitAbilityLevel(u,'A2AI', 3)
		elseif GetHeroLevel(u)> 7 then
			call SetUnitAbilityLevel(u,'A2AI', 2)
		elseif GetHeroLevel(u)> 4 then
			call UnitAddPermanentAbility(u,'A2AI')
		endif
	endif
endfunction
function W7E takes integer id returns integer
	call W6E(GetTriggerUnit(), id)
	//if id =='A2JR' then
	//	return 'A2JK'
	//else
	//if id =='Z318' then
	//	return 'A0BR'
	//else
		
	if id =='QF87' then
		return ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID
	elseif id =='P247' then
		return 'A086'
	endif
	return id
endfunction
function W8E takes integer W9E returns integer
	local integer i = 1
	local integer k = 0
	loop
		if W9E == PassiveSkill_Learned[i]or W9E == PassiveSkill_Show[i]or W9E == PassiveSkill_Real[i]or W9E == PassiveSkill_SpellBook[i] then
			set k = i
		endif
		set i = i + 1
	exitwhen k > 0 or i > PassiveAbilityMaxCount
	endloop
	return k
endfunction
function W8EP takes integer W9E returns integer
	local integer i = 1
	local integer k = 0
	loop
		if W9E == PassiveSkill_Learned[i]or W9E == PassiveSkill_Show[i]or W9E == PassiveSkill_Illusion[i] or W9E == PassiveSkill_Real[i]or W9E == PassiveSkill_SpellBook[i] then
			set k = i
		endif
		set i = i + 1
	exitwhen k > 0 or i > PassiveAbilityMaxCount
	endloop
	return k
endfunction
