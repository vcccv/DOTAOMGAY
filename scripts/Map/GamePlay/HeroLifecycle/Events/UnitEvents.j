function RegisterOtherEvent takes unit whichUnit returns nothing
	local integer level
	local trigger trig
	local integer i
	// 给英雄注册学习技能事件
	set trig = CreateTrigger()
	call TriggerRegisterUnitEvent(trig, whichUnit, EVENT_UNIT_HERO_SKILL)
	call TriggerAddCondition(trig, Condition(function W5E))
	
	call SaveUnitHandle(HY, GetHandleId(trig), 0, whichUnit)

	/*
	set i = 1
	loop
		set level = GetUnitAbilityLevel(whichUnit, PassiveSkill_Learned[i])
		if level == 0 and PassiveSkill_SpellBook[i]> 0 then
			call UnitRemoveAbility(whichUnit, PassiveSkill_SpellBook[i])
			call UnitRemoveAbility(whichUnit, PassiveSkill_Buff[i])
		endif
		set i = i + 1
	exitwhen i > PassiveAbilityMaxCount
	endloop
	*/
	set trig = null
endfunction
