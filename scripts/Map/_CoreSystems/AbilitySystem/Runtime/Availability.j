function SetPlayerAbilityAvailableEx takes player p, integer abilId, boolean b returns nothing
	call SaveBoolean(ObjectHashTable, GetHandleId(p), abilId, b == false)
	call SetPlayerAbilityAvailable(p, abilId, b)
endfunction

// 使得该技能不会受到重置单位所有冷却的影响
function SetSkillDisableRefreshCoolDown takes integer skillId returns nothing
	set DisableRefreshCoolDownSkillId[0] = DisableRefreshCoolDownSkillId[0] + 1
	set DisableRefreshCoolDownSkillId[DisableRefreshCoolDownSkillId[0]] = skillId
endfunction

// 重置单位技能 但有一些技能是不会被重置的
function UnitResetCooldownEx takes unit whichUnit returns nothing
	//local integer i = 0
	//loop
	//exitwhen i > DisableRefreshCoolDownSkillId[0]
	//	if GetUnitAbilityLevel(whichUnit, DisableRefreshCoolDownSkillId[i]) > 0 then
	//		set Temp__ArrayReal[i] = YDWEGetUnitAbilityState(whichUnit, DisableRefreshCoolDownSkillId[i], 1)
	//	endif
	//	set i = i + 1
	//endloop
	call UnitResetCooldown(whichUnit)
	//set i = 0
	//loop
	//exitwhen i > DisableRefreshCoolDownSkillId[0]
	//	if Temp__ArrayReal[i] > 0 then
	//		call YDWESetUnitAbilityState(whichUnit, DisableRefreshCoolDownSkillId[i], 1, Temp__ArrayReal[i])
	//	endif
	//	set i = i + 1
	//endloop
endfunction

//设置技能冷却
function Japi_SetUnitAbilityCoolDown1 takes unit u, integer id, real cd returns nothing
	if GetUnitAbilityLevel(u, id) == 0 or cd == 0.00 then
		return
	endif
	call YDWESetUnitAbilityState(u, id, 1, cd)
endfunction
