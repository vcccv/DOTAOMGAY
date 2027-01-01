scope Overpower

    //***************************************************************************
    //*
    //*  超强力量
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_OVERPOWER = GetHeroSKillIndexBySlot(HERO_INDEX_URSA, 2)
    endglobals

    function OverpowerOnAttackStart takes nothing returns nothing
        local integer charges

        if GetUnitAbilityLevel(DESource, 'A1N7') > 0 then
            set charges = LoadInteger(HY, GetHandleId(DESource), 'A1N7' + 1)
            if charges > 1 then
                call SaveInteger(HY, GetHandleId(DESource), 'A1N7' + 1, charges - 1)
            else
                call RemoveSavedInteger(HY, GetHandleId(DESource), 'A1N7' + 1)
                call UnitRemoveAbility(DESource, 'A1N7')
                call UnitRemoveAbility(DESource, 'B0CH')
                call UnitRemoveAbility(DESource, 'A1N3')
            endif
        endif
    endfunction

    function OverpowerOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("OverpowerOnAttackStart", -2)
    endfunction

    function OverpowerOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())

        call UnitAddAbilityToTimed(caster, 'A1N7', 1, 15, 'B0CH')
        if GetUnitAbilityLevel(caster, 'A0CY') == 0 then
            call UnitAddAbilityToTimed(caster, 'A1N3', 1, 15, 0)
        endif
        call SaveInteger(HY, GetHandleId(caster), 'A1N7' + 1, 2 + level)

        set caster = null
    endfunction

endscope
