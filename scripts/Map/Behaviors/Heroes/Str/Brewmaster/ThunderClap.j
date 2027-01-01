scope ThunderClap

    function ThunderClapOnSpellEffect takes nothing returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(GetTriggerUnit()), 'e00E', GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 0)
        call UnitAddAbility(dummy, 'A3ID')
        call SetUnitAbilityLevel(dummy, 'A3ID', GetUnitAbilityLevel(GetTriggerUnit(), 'A06M'))
        call IssueImmediateOrderById(dummy, 852096)
        set dummy = null
    endfunction

endscope
