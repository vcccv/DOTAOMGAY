scope Rearm

    function RearmOnSpellFinish takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        call TWE(caster, true)
        call FixUnitSkillsBug(caster)
        set caster = null
    endfunction

endscope
