scope LVLDeath

    //***************************************************************************
    //*
    //*  死亡
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_LVL_DEATH = GetHeroSKillIndexBySlot(HERO_INDEX_DOOM, 3)
    endglobals

    function LVLDeathOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer targetLevel = GetHeroLevel(target)
        local integer level = GetUnitAbilityLevel(caster, 'A094')
        local real damage = 75 + 50 * level

        if (IsUnitType(caster, UNIT_TYPE_HERO) or HaveSavedHandle(HY, GetHandleId(caster), 0)) and (ModuloInteger(targetLevel, 7 - level) == 0 or targetLevel == 25) then
            set damage = damage + GetUnitState(target, UNIT_STATE_MAX_LIFE) * .2
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Demon\\DemonBoltImpact\\DemonBoltImpact.mdl", target, "chest"))
        endif

        call UnitDamageTargetEx(caster, target, 1, damage)
        call TDV(target)

        set caster = null
        set target = null
    endfunction

endscope
