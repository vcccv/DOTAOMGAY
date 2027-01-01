function BGO takes integer i returns integer
	local integer level = LoadInteger(OtherHashTable, GetHandleId(GetOwningPlayer(GetTriggerUnit())),'0BKB')
	if (i =='A11F' or i =='A11E' or i =='A0S3' or i =='A11D' or i =='A11G' or i =='A11H') == false then
		return 0
	endif
	if level == 0 then
		return 'A11B'
	elseif level == 9 then
		return 'A11A'
	elseif level == 8 then
		return 'A0S2'
	elseif level == 7 then
		return 'A119'
	elseif level == 6 then
		return 'A11C'
	elseif level == 5 then
		return 'A118'
	endif
	return 0
endfunction
function BHO takes integer i returns integer
	local integer lv = LoadInteger(OtherHashTable, GetHandleId(GetOwningPlayer(GetTriggerUnit())),'0BKB')
	if lv == 0 then
		return 10
	else
		return lv
	endif
	return 0
endfunction

function BKO takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	//local unit dummy = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)

	local real duration = BHO(GetSpellAbilityId())


	call N1X(whichUnit, BKB_SPELL_IMMUNITY_BOOK_ID, duration)
	call UnitMakeAbilityPermanent(whichUnit, true, BKB_SPELL_IMMUNITY_BOOK_ID)
	call SetPlayerAbilityAvailableEx(GetOwningPlayer(whichUnit), BKB_SPELL_IMMUNITY_BOOK_ID, false)
	call UnitMakeAbilityPermanent(whichUnit, true,'A0S6')
	call UnitMakeAbilityPermanent(whichUnit, true,'A0S2')

	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Avatar\\AvatarCaster.mdl", whichUnit, "origin"))
	// 马甲放反魔法护盾
	//call UnitAddAbility(dummy, BGO(GetSpellAbilityId()))
	//call IssueTargetOrderById(dummy, 852186, whichUnit)
	// 驱散负面Buff
	call UnitDispelBuffs(whichUnit, false)
	// 驱散缴械
	call UnitDispelDisarmBuff(whichUnit)
	// 小鸡BKB 3倍缩放
	if IsUnitCourier(whichUnit) then
		call AddUnitModelScalePercentByDuration(whichUnit, duration, 2, 'A0S2', HTKEY_SCALE_BLACK_KING_BAR)
	else
		call AddUnitModelScalePercentByDuration(whichUnit, duration, 0.4, 'A0S2', HTKEY_SCALE_BLACK_KING_BAR)
	endif

	set whichUnit = null
	//set dummy = null
endfunction
function GYE takes nothing returns nothing
	if BGO(GetSpellAbilityId())> 0 then
		call BKO()
	endif
endfunction
