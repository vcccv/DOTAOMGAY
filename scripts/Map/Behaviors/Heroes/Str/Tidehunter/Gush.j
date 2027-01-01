scope Gush

    //***************************************************************************
    //*
    //*  巨浪
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_GUSH = GetHeroSKillIndexBySlot(HERO_INDEX_TIDEHUNTER, 1)
    endglobals

    private struct GushWave extends array
        real damage
        integer level

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call CreateFogModifierTimedForPlayer(GetOwningPlayer(sw.owner), 2., GetUnitX(target), GetUnitY(target), 200.)
                call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", target, "origin"))
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
                call UnitAddAbilityToTimed(target, 'A3JR', thistype(sw).level, 4, 0)
                call UnitAddAbilityToTimed(target, 'A3JS', 1, 4, 'B3JS')
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function GushMissileOnHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer level = GetUnitAbilityLevel(caster, 'A046')

        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", target, "chest"))
        call UnitAddAbilityToTimed(target, 'A3JR', level, 4, 0)
        call UnitAddAbilityToTimed(target, 'A3JS', 1, 4, 'B3JS')
        call UnitDamageTargetEx(caster, target, 1, 60. + level * 50.)

        set caster = null
        set target = null
    endfunction

    function GushOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local boolean isUpgraded = GetSpellAbilityId() == 'A3OH'
        local real distance = 1200. + GetUnitCastRangeBonus(caster)

        if not isUpgraded then
            if not UnitHasSpellShield(target) then
                call LaunchMissileDummyById(caster, target, 'h0EN', "GushMissileOnHit", 4000, false, true)
            endif
        else
            if target == null then
                set tx = GetSpellTargetX()
                set ty = GetSpellTargetY()
                set angle = RadianBetweenXY(x, y, tx, ty)
            else
                set tx = GetUnitX(target)
                set ty = GetUnitY(target)
                if target == caster then
                    set angle = GetUnitFacing(caster) * bj_DEGTORAD
                else
                    set angle = RadianBetweenXY(x, y, tx, ty)
                endif
            endif
            set sw = Shockwave.CreateFromUnit(caster, angle, distance)
            call sw.SetSpeed(1500.)
            call sw.SetModelScale(2.0)
            set sw.modelScale = 2.0
            set sw.minRadius = 240.
            set sw.maxRadius = 240.
            set sw.model = "war3mapImported\\GushAoE.mdl"
            set GushWave(sw).damage = 60 + 50 * level
            set GushWave(sw).level = level
            call GushWave.Launch(sw)
        endif

        set caster = null
        set target = null
    endfunction

endscope
