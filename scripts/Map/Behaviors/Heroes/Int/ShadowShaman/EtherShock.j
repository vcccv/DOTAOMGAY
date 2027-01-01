scope EtherShock

    function EtherShockOnSpellEffect takes nothing returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(GetTriggerUnit()), 'e00E', GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), GetUnitFacing(GetTriggerUnit()))
        call UnitAddAbility(dummy, 'A3IB')
        call SetUnitAbilityLevel(dummy, 'A3IB', GetUnitAbilityLevel(GetTriggerUnit(), 'A010'))
        call IssueTargetOrderById(dummy, 852587, GetSpellTargetUnit())
        set dummy = null
    endfunction

endscope
