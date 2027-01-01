scope DragonBlood

    //***************************************************************************
    //*
    //*  龙族血统
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DRAGON_BLOOD = GetHeroSKillIndexBySlot(HERO_INDEX_DRAGON_KNIGHT, 3)
    endglobals

    // 刷新幻象的护甲（由 UnitIllusion.j 通过 ExecuteFunc 调用）
    function SyncIllusionUnitDragonBlood takes nothing returns nothing
        local unit illusion = TempUnit
        local integer level = Q2

        call UnitAddBaseArmorBonus(illusion, 3 * level)
        set illusion = null
    endfunction

    function DragonBloodOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()

        call UnitAddBaseArmorBonus(owner, 3)
        set owner = null
    endfunction

endscope
