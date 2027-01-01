scope QueenOfPainBlink

    //***************************************************************************
    //*
    //*  闪烁
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_QOP_BLINK = GetHeroSKillIndexBySlot(HERO_INDEX_QUEEN_OF_PAIN, 2)
    endglobals

    function QopBlinkOnSpellChannel takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real baseRange = MHAbility_GetLevelDefDataReal(GetSpellAbilityId(), level, ABILITY_LEVEL_DEF_DATA_DATA_A)

        call MHAbility_SetAbilityCustomLevelDataReal(GetSpellAbility(), level, ABILITY_LEVEL_DEF_DATA_DATA_A, baseRange + GetUnitCastRangeBonus(caster))

        set caster = null
    endfunction

endscope
