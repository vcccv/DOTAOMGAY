// 英雄升级时添加技能
function HeroLevelUp takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local integer heroLevel = GetHeroLevel(u)
	local integer playerId = GetPlayerId(GetOwningPlayer(u))
	local integer abilityId
	local integer i = 0
	local integer k = 0
	local integer YRE
	local boolean b = false
	local integer extraSkillLevel = 0 // 第5格额外技能的等级
	local integer passiveSkillIndex = 0 
	local boolean bb = false
	// 如果有1个额外技能 代表有第5格技能
	if ExtraSkillsCount >= 1 then
		if heroLevel >= 5 then
			set abilityId = HeroSkill_BaseId[PlayerSkillIndices[playerId * MAX_SKILL_SLOTS + 5]]
			set abilityId = W7E(abilityId)
			set YRE = W8E(abilityId)
			set i = GetScepterUpgradeIndexByBaseId(abilityId)
		endif
		if heroLevel >= 5 and IP[playerId * 2 + 1]== 0 then
			call UnitAddPermanentAbility(u, abilityId)
			set b = true
			set extraSkillLevel = 1
		endif
		if heroLevel >= 8 and IP[playerId * 2 + 1]== 1 then
			set b = true
			set extraSkillLevel = 2
		endif
		if heroLevel >= 11 and IP[playerId * 2 + 1]== 2 then
			set b = true
			set extraSkillLevel = 3
		endif
		if heroLevel >= 14 and IP[playerId * 2 + 1]== 3 then
			set b = true
			set extraSkillLevel = 4
		endif
		if b then
			if extraSkillLevel > 1 then
				// debug call SingleDebug(" 1 技能名 " + GetObjectName(abilityId) )
				call UnitSetAbilityLevelWhenAlive(u, abilityId, extraSkillLevel)
				if i > 0 and GetUnitAbilityLevel(u, ScepterUpgrade_ModifyId[i])> 0 then
					set abilityId = ScepterUpgrade_UpgradedId[i]
				endif
				call UnitSetAbilityLevelWhenAlive(u, abilityId, extraSkillLevel)
				if (abilityId =='A1C0' and GetUnitAbilityLevel(u,'A418')> 0) then
					call UnitSetAbilityLevelWhenAlive(u, HeroSkill_SpecialId[PlayerSkillIndices[playerId * MAX_SKILL_SLOTS + 5]], extraSkillLevel)
				endif
				//if YRE > 0 then
				//	call SetUnitAbilityLevel(u, PassiveSkill_Show[YRE], extraSkillLevel)
				//endif
			endif
			call FormlessSyncCopyLevel.evaluate(u, abilityId, extraSkillLevel)
			call SaveInteger(HY,'0GAL', 1488, extraSkillLevel)
			call SaveUnitHandle(HY,'0GTU', 1488, u)
			call SaveInteger(HY,'0GLS', 1488, abilityId)
			set IP[playerId * 2 + 1] = extraSkillLevel
			if extraSkillLevel == 1 then
				// 添加 1 级技能
				if HaveSavedString(ObjectHashTable, abilityId, 1000) then
					call ExecuteFunc(LoadStr(ObjectHashTable, abilityId, 1000))
				endif
			else
				if HaveSavedString(ObjectHashTable, abilityId,1001) then
					call ExecuteFunc(LoadStr(ObjectHashTable, abilityId,1001))
				endif
			endif
			if abilityId !='A1IQ' then
				call W1V(u, abilityId, extraSkillLevel)
			endif
			call W4E(abilityId)
		endif
	endif
	set bb = b
	set b = false
	set extraSkillLevel = 0
	//============================================
	// 如果有2个额外技能 代表有第6格额外大招
	if ExtraSkillsCount >= 2 then
		if heroLevel >= 8 then
			set abilityId = HeroSkill_BaseId[PlayerSkillIndices[playerId * MAX_SKILL_SLOTS + 6]]
			set YRE = W8E(abilityId)
			set abilityId = W7E(abilityId)
			set i = GetScepterUpgradeIndexByBaseId(abilityId)
		endif
		if heroLevel >= 8 and IP[playerId * 2 + 2]== 0 then
			call UnitAddPermanentAbility(u, abilityId)
			if i > 0 then
				call UnitMakeAbilityPermanent(u, true, ScepterUpgrade_UpgradedId[i])
			endif
			set b = true
			set extraSkillLevel = 1
		endif
		if i > 0 and GetUnitAbilityLevel(u, ScepterUpgrade_ModifyId[i])> 0 then
			set abilityId = ScepterUpgrade_UpgradedId[i]
		endif
		if heroLevel >= 13 and IP[playerId * 2 + 2]== 1 then
			set b = true
			set extraSkillLevel = 2
		endif
		if heroLevel >= 18 and IP[playerId * 2 + 2]== 2 then
			set b = true
			set extraSkillLevel = 3
		endif
		if b then
			if extraSkillLevel > 1 then
				call UnitSetAbilityLevelWhenAlive(u, abilityId, extraSkillLevel)
				if YRE > 0 then
					call UnitSetAbilityLevelWhenAlive(u, PassiveSkill_Show[YRE], extraSkillLevel)
				endif
			endif
			call UnitSetAbilityLevelWhenAlive(u, abilityId, extraSkillLevel)
			if i > 0 and GetUnitAbilityLevel(u, ScepterUpgrade_ModifyId[i])> 0 then
				set abilityId = ScepterUpgrade_UpgradedId[i]
			endif
			call UnitSetAbilityLevelWhenAlive(u, abilityId, extraSkillLevel)
			call FormlessSyncCopyLevel.evaluate(u, abilityId, extraSkillLevel)
			call SaveInteger(HY,'0GAL', 1488, extraSkillLevel)
			call SaveUnitHandle(HY,'0GTU', 1488, u)
			call SaveInteger(HY,'0GLS', 1488, abilityId)
			set IP[playerId * 2 + 2] = extraSkillLevel
			if extraSkillLevel == 1 then
				if HaveSavedString(ObjectHashTable, abilityId, 1000) then
					call ExecuteFunc(LoadStr(ObjectHashTable, abilityId, 1000))
				endif
			else
				if HaveSavedString(ObjectHashTable, abilityId,1001) then
					call ExecuteFunc(LoadStr(ObjectHashTable, abilityId,1001))
				endif
			endif
			if abilityId !='A065' then
				call W1V(u, abilityId, extraSkillLevel)
			endif
			call W4E(abilityId)
		endif
	endif
	set bb = bb or b
	set u = null
endfunction
