scope ManaDrain

    //***************************************************************************
    //*
    //*  法力汲取
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MANA_DRAIN = GetHeroSKillIndexBySlot(HERO_INDEX_LION, 3)
    endglobals

    // Area = 最远汲取距离，适配以太
    function LionManaDrainOnSpellChannel takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real baseRange = GetAbilityRealLevelFieldById(GetSpellAbilityId(), level, ABILITY_LEVEL_DEF_DATA_AREA)

        call SetAbilityRealLevelField(GetSpellAbility(), level, ABILITY_LEVEL_DEF_DATA_AREA, baseRange + GetUnitCastRangeBonus(caster))

        set caster = null
    endfunction

endscope
