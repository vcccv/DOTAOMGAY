// 有再装填
function IsUnitHaveRearmAbility takes unit u returns boolean
	return GetUnitAbilityLevel(u,'Y076') == 1 or GetUnitAbilityLevel(u,'A065')> 0 or GetUnitAbilityLevel(u,'A527')> 0 or GetUnitAbilityLevel(u,'A528')> 0 or IsPlayerSkillPickedByIndex(GetOwningPlayer(u), 76)
endfunction

// 技能Id是攻击特效
function IsAutocastOrb takes integer id returns boolean
	return id =='A0DY' or id =='A1WB' or id =='A026' or id =='A09V' or id =='AHfa' or id =='A0LZ' or id =='A0OI'
endfunction
function IsDodgeableAbilityId takes integer id returns boolean
	return id =='A0ME' or id =='AEbl' or id =='AIbk' or id =='QB08' or id =='A3FJ' or id =='A01O' or id =='A0FN' or id =='A14O'
endfunction

// 判断技能Id是否为变身技能
function IsMetamorphosisSkill takes integer id returns boolean
	return id =='A0AG' or id =='QM01' or id =='A0BE' or id =='QM00' or id =='QB0K' or id =='ANcr' or id =='QB0L' or id =='A2H0' or id =='QM02' or id =='QM03' or id =='QM04' or id =='A1RI' or id =='A332' or id =='A2M0' or id =='A2H1'
endfunction

function IsNotItemAbility takes integer abilityId returns boolean
	//local integer i = 1
	//loop
	//exitwhen i > EY
		//if T0V == VY[i] then
		return not LoadBoolean(ObjectData, OBJ_HTKEY_IS_ITEM_ABILITY, abilityId)	
		//	return false
		//endif
	//	set i = i + 1
	//endloop
	//return true
endfunction

// 是终极技能
function IsUltimateSkill takes integer id returns boolean
	if not IsNotItemAbility(id) then
		return false
	endif
	return GetAbilityReqLevelById(id) == 6
endfunction

// 激活的开关类技能
function LNX takes integer id returns boolean
	return id =='A0ES' or id =='A43P' or id =='A0QN' or id =='A2TH' or id =='A21F' or id =='A21G' or id =='A21H' or id =='A1S9' or id ==SPIRITS_IN_ABILITY_ID or id ==SPIRITS_OUT_ABILITY_ID or id =='A1S9' or id =='A06K' or id =='A1VG' or id =='A28Q' or id =='A1WF' or id =='A0T8' or id =='A0T7' or id =='A20N' or id =='A1Z2' or id =='A1Z3' or id =='A205' or id =='A14A' or id =='A269' or id =='A2KG' or id =='A21J' or id =='A27X' or id =='A28Y' or id =='A24E' or id =='A1ZH' or id =='A1WO' or id =='A1FQ' or id =='A0TE' or id =='A2JO' or id =='A2FX' or id =='A0MP' or id =='A2KE' or id =='A2KH' or id =='A2K9' or id =='A2JL' or id =='A2O2' or id =='A2MB' or id =='A21J' or id =='A2MC' or id =='A1NH' or id =='A2LI' or id =='A2TK' or id =='A1MO' or id =='A527' or id =='A528'
endfunction
