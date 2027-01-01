scope Phantasm

    //***************************************************************************
    //*
    //*  混沌之军
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_PHANTASM = GetHeroSKillIndexBySlot(HERO_INDEX_CHAOS_KNIGHT, 4)
    endglobals

    function PhantasmOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local integer count = level + GetRandomInt(0, 1)
        local real damageDealt = 1.0
        local real damageTaken = 2.25
        local integer buffId = 'Bcki'
        local real dur = 34.
        local real delay = 0.5
        local string specialArt = "war3mapImported\\MirrorImageCKCaster_7.mdx"
        local string missileArt = "Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageMissile.mdl"
        local real missileSpeed = 1000
        local real rng = 128.
        local real area = 1000.

        if not IsUnitType(caster, UNIT_TYPE_MELEE_ATTACKER) then
            set damageDealt = 0.80
            set damageTaken = 2.50
            call SetUnitAbilityLevelCooldown(caster, GetSpellAbility(), level, 100.)
        else
            call SetUnitAbilityLevelCooldown(caster, GetSpellAbility(), level, 80.)
        endif

        call UnitMirrorImage(caster, count, damageDealt, damageTaken, buffId, dur, delay, specialArt, missileArt, missileSpeed, rng, area)

        set caster = null
    endfunction

endscope
