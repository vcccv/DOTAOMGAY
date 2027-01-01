scope MidnightPulse

    function MidnightPulseOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        call UnitAddAbility(dummy, 'A415')
        if IssuePointOrderById(dummy, 852221, GetSpellTargetX(), GetSpellTargetY()) == false then
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
            call UnitResetCooldownEx(dummy)
            if IssuePointOrderById(dummy, 852221, GetSpellTargetX(), GetSpellTargetY()) == false then
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), "无法在此释放午夜凋零")
            endif
        endif
        call KillUnit(dummy)
        set caster = null
        set dummy = null
    endfunction

    function MidnightPulseOnSpellEffect takes nothing returns nothing
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit caster = GetTriggerUnit()
        local real x0 = GetUnitX(caster)
        local real y0 = GetUnitY(caster)
        local unit dummyCaster = CreateUnit(GetOwningPlayer(caster), 'e00E', x0, y0, 0)
        call UnitApplyTimedLife(dummyCaster, 'BTLF', 8)
        call UnitAddAbility(dummyCaster, 'A0B2')
        call SetUnitAbilityLevel(dummyCaster, 'A0B2', GetUnitAbilityLevel(caster, 'A0B1'))
        if IssuePointOrderById(dummyCaster, 852221, x, y) == false then
        endif
        set caster = null
        set dummyCaster = null
    endfunction

endscope
