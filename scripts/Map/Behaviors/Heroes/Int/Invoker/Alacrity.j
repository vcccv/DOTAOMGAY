
scope Alacrity

    globals
        constant integer SKILL_INDEX_ALACRITY = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_WEX, 1)
    endglobals

    // 灵动迅捷
    function AlacrityOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), 'Z607')
        call UnitAddAbilityToTimed(target, 'A0VJ', level, 13, 0)
        call UnitAddAbilityToTimed(target, 'A109', level, 13, 0)
        set target = null
    endfunction

endscope
