function ItemRefresherOrbOnSpellEffect takes nothing returns nothing
	local unit u = GetTriggerUnit()
	if GetSpellAbilityId()=='A02W' then
		//call FlushChildHashtable(PassiveAbilityCooldown, GetHandleId(u))
		//	call UnitResetCooldownEx(u)
		call UnitResetCooldownEx(u)
		//call FixUnitSkillsBug(u)
	endif
endfunction
