scope CarrionSwarm

    //***************************************************************************
    //*
    //*  食腐蝠群
    //*
    //***************************************************************************
    private struct CarrionSwarmWave extends array
        real damage

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\CarrionSwarm\\CarrionSwarmDamage.mdl", target, "origin"))
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function CarrionSwarmOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 810. + GetUnitCastRangeBonus(caster)
        local real damage

        if level == 1 then
            set damage = 100
        elseif level == 2 then
            set damage = 175
        elseif level == 3 then
            set damage = 250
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
            set target = null
        endif

        set sw = Shockwave.CreateFromUnit(caster, angle, distance)
        call sw.SetSpeed(1100.)
        set sw.minRadius = 110.
        set sw.maxRadius = 300.
        set sw.model = "Abilities\\Spells\\Undead\\CarrionSwarm\\CarrionSwarmMissile.mdl"
        set CarrionSwarmWave(sw).damage = damage
        call CarrionSwarmWave.Launch(sw)

        set caster = null
    endfunction

endscope
