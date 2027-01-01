scope MirrorImage

    //***************************************************************************
    //*
    //*  镜像
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MIRROR_IMAGE = GetHeroSKillIndexBySlot(HERO_INDEX_NAGA_SIREN, 1)
    endglobals

    function MirrorImageOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local integer maxCount = 3
        local real damageDealt = 0.25 + level * 0.05
        local real damageTaken = 7.00 - level * 1.
        local integer buffId = 'Bngi'
        local real dur = 30.
        local real delay = 0.3
        local real missileSpeed = 1000.
        local real rng = 128.
        local real area = 1000.
        local string specialArt = "war3mapImported\\NagaSirenMirrorImage_4.mdx"
        local string missileArt = "Abilities\\Spells\\Orc\\MirrorImage\\MirrorImageMissile.mdl"

        if not IsUnitType(caster, UNIT_TYPE_MELEE_ATTACKER) then
            set damageDealt = 0.20 + level * 0.05
            set damageTaken = 7.50 - level * 1.
            call SetUnitAbilityLevelCooldown(caster, GetSpellAbility(), level, 50.)
        else
            call SetUnitAbilityLevelCooldown(caster, GetSpellAbility(), level, 40.)
        endif

        call UnitMirrorImage(caster, maxCount, damageDealt, damageTaken, buffId, dur, delay, specialArt, missileArt, missileSpeed, rng, area)

        set caster = null
    endfunction

endscope
