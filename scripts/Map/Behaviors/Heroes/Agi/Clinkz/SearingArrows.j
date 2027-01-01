scope SearingArrows

    function SearingArrowsOnLearn takes nothing returns nothing
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), 'A303')
        if level == 1 then
            call UnitAddPermanentAbility(GetTriggerUnit(), 'AHfa')
        endif
        call SetUnitAbilityLevel(GetTriggerUnit(), 'AHfa', level)
    endfunction

endscope
