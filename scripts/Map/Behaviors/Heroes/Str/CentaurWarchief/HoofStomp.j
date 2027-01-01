scope HoofStomp

    //***************************************************************************
    //*
    //*  马蹄践踏
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_HOOF_STOMP = GetHeroSKillIndexBySlot(HERO_INDEX_CENTAUR_WARCHIEF, 1)
    endglobals

    function HoofStompDamagedEvent takes nothing returns nothing
        local integer level = GetUnitAbilityLevel(DESource, 'A3IA')

        if level > 0 then
            call CommonUnitAddStun(DETarget, level * .25 + 1.75, false)
        endif
    endfunction

    function HoofStompOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        call UnitAddAbility(dummy, 'A3IA')
        call TGV(1)
        call SetUnitAbilityLevel(dummy, 'A3IA', GetUnitAbilityLevel(caster, 'A00S'))
        call IssueImmediateOrderById(dummy, 852127)
        call UnitRemoveAbility(dummy, 'A3IA')

        set caster = null
        set dummy = null
    endfunction

endscope
