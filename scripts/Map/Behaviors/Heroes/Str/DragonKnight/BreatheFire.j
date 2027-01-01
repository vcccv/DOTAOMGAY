scope BreatheFire

    //***************************************************************************
    //*
    //*  火焰气息
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_BREATHE_FIRE = GetHeroSKillIndexBySlot(HERO_INDEX_DRAGON_KNIGHT, 1)
    endglobals

    private struct BreatheFireWave extends array
        real damage
        integer level

        static method OnCollide takes Shockwave sw, unit target returns boolean
            local integer lv

            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
                set lv = thistype(sw).level
                call UnitAddAbilityToTimed(target, 'A3KW' - 1 + lv, 1, 11, 'B387')
                call UnitMakeAbilityPermanent(target, true, 'A3KS' - 1 + lv)
                call SetPlayerAbilityAvailable(GetOwningPlayer(target), 'A3KW' - 1 + lv, false)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function BreatheFireOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 650. + GetUnitCastRangeBonus(caster)
        local real damage

        if level == 1 then
            set damage = 90
        elseif level == 2 then
            set damage = 170
        elseif level == 3 then
            set damage = 240
        else
            set damage = 300
        endif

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
        call sw.SetSpeed(1050.)
        call sw.FixTimeScale(0.5)
        set sw.minRadius = 150.
        set sw.maxRadius = 250.
        set sw.model = "Abilities\\Spells\\Other\\BreathOfFire\\BreathOfFireMissile.mdl"
        set BreatheFireWave(sw).damage = damage
        set BreatheFireWave(sw).level = level
        call BreatheFireWave.Launch(sw)

        set caster = null
        set target = null
    endfunction

endscope
