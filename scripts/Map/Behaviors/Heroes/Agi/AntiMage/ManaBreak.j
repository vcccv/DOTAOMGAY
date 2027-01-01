scope ManaBreak

    function ManaBreakOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'P133') > 0 and not IsUnitBroken(DESource) and GetUnitState(DETarget, UNIT_STATE_MANA) > 0 then
            call B2O(DESource, DETarget, 16 + 12 * GetUnitAbilityLevel(DESource, 'P133'))
        endif
    endfunction

    function ManaBreakOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ManaBreakOnAttack", 4)
    endfunction

endscope
