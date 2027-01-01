// 法术护盾
function UnitHasSpellShield takes unit u returns boolean
	return GetUnitAbilityLevel(u,'B0BI')> 0 or GetUnitAbilityLevel(u,'BNss')> 0 or GetUnitAbilityLevel(u,'B0EV')> 0
endfunction

function X4X takes unit u returns boolean
	return IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) == false and(GetUnitAbilityLevel(u,'A1N3')> 0 or GetUnitAbilityLevel(u,'A12Q') == 1 or UnitGetStateBonus(u, UNIT_BONUS_ATTACK_SPEED)> 200)
endfunction

function OYX takes unit u returns boolean
	return HaveSavedHandle(HY, GetHandleId(u),'FRZH')
endfunction
function OZX takes unit O_X returns boolean
	return IsUnitWard(O_X) and IsPlayerValid(GetOwningPlayer(O_X))
endfunction

function O4X takes unit u returns boolean
	return IsUnitType(u, UNIT_TYPE_HERO) and IsUnitIllusion(u) == false and GetUnitTypeId(u)!='H00M' and GetUnitTypeId(u)!='H00Y' and GetUnitTypeId(u)!='H07G' and GetUnitTypeId(u)!='H0B8' and GetUnitTypeId(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))]) != GetUnitTypeId(u)
endfunction

function IsSoldierTypeId takes integer id returns boolean
	return id =='ugho' or id =='unec' or id =='esen' or id =='edry' or id =='u001' or id =='u002' or id =='e00V' or id =='e00W' or id =='ebal' or id =='e026' or id =='umtw' or id =='u00R'
endfunction
