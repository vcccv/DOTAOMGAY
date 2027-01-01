scope Void

    function VoidOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy

        if O6X() == false then
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), bj_UNIT_FACING)
            call UnitAddPermanentAbility(dummy, 'A02R')
            call IssueTargetOrderById(dummy, 852075, target)
        else
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), bj_UNIT_FACING)
            call UnitAddPermanentAbility(dummy, 'A1H1')
            call IssueTargetOrderById(dummy, 852075, target)
        endif

        set caster = null
        set target = null
        set dummy = null
    endfunction

endscope
