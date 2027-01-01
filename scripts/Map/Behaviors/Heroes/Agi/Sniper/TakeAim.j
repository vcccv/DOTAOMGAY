scope TakeAim

    function SyncIllusionUnitTakeAim takes nothing returns nothing
        local unit illusion = TempUnit
        local integer level = Q2
        call UnitAddAttackRangeBonus(illusion, 100. * level)
        set illusion = null
    endfunction

    function TakeAimOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        call UnitAddAttackRangeBonus(owner, 100.)
        set owner = null
    endfunction

endscope
