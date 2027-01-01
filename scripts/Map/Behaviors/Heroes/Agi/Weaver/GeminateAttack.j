scope GeminateAttack

    function GeminateAttackOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        call UnitMakeAbilityPermanent(owner, true, 'A0CN')
        call UnitMakeAbilityPermanent(owner, true, 'A0CR')
        call UnitMakeAbilityPermanent(owner, true, 'A0CS')
        call UnitMakeAbilityPermanent(owner, true, 'A0CM')
        set owner = null
    endfunction

endscope
