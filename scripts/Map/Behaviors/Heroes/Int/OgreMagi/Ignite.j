scope Ignite

    //***************************************************************************
    //*
    //*  引燃
    //*
    //***************************************************************************
    function IgniteOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call UnitAddAbility(dummy, 'A3IK')
        call SetUnitAbilityLevel(dummy, 'A3IK', GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call IssueTargetOrderById(dummy, 852662, GetSpellTargetUnit())

        set dummy = null
        set caster = null
    endfunction

endscope
