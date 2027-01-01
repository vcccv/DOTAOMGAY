scope DragonSlave

    //***************************************************************************
    //*
    //*  龙破斩
    //*
    //***************************************************************************
    private struct DragonSlaveWave extends array
        real damage

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function DragonSlaveOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 1075. + GetUnitCastRangeBonus(caster)
        local real damage

        if level == 1 then
            set damage = 110
        elseif level == 2 then
            set damage = 180
        elseif level == 3 then
            set damage = 250
        else
            set damage = 320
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
        call sw.SetSpeed(1200.)
        set sw.minRadius = 275.
        set sw.maxRadius = 200.
        set sw.model = "units\\human\\phoenix\\phoenix.mdl"
        set DragonSlaveWave(sw).damage = damage
        call DragonSlaveWave.Launch(sw)

        set caster = null
    endfunction

endscope
