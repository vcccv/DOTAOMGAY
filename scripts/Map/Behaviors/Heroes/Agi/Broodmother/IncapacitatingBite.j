scope IncapacitatingBite

    private function ApplyBiteDebuff takes unit attacker, unit target returns nothing
        call UnitAddAbilityToTimed(target, 'A3PV' - 1 + GetUnitAbilityLevel(attacker, 'A0BK'), 1, 2, 'B01D')
        call EnableAttackEffectByTime(9, 2.5)
    endfunction

    function IncapacitatingBiteOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'Q0BK') > 0 and not IsUnitBroken(DESource) and not IsUnitWard(DETarget) then
            call ApplyBiteDebuff(DESource, DETarget)
        endif
    endfunction

    function IncapacitatingBiteOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        call UnitMakeAbilityPermanent(owner, true, 'A0BM')
        call UnitMakeAbilityPermanent(owner, true, 'A0BL')
        call UnitMakeAbilityPermanent(owner, true, 'A0BN')
        call UnitMakeAbilityPermanent(owner, true, 'A0BO')
        set owner = null
    endfunction

    function IncapacitatingBiteOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("IncapacitatingBiteOnAttack", 3)
    endfunction

endscope
