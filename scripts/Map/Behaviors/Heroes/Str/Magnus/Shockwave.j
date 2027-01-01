scope MagnusShockwave

    //***************************************************************************
    //*
    //*  震荡波
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SHOCKWAVE = GetHeroSKillIndexBySlot(HERO_INDEX_MAGNUS, 1)

        private constant integer SHOCKWAVE_SCEPTER_ABILITY_ID = 'A3Y8'
        private constant integer SHOCKWAVE_RETURN_SLOW_ID = 'A3Y9'
        private constant integer SHOCKWAVE_RETURN_BUFF_ID = 'a3Y9'
    endglobals

    private struct ReturnWave extends array
        real damage

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                if not IsHeroUnitId(GetUnitTypeId(target)) then
                    call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage * 0.5)
                else
                    call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
                endif
                call UnitAddAbilityToTimed(target, SHOCKWAVE_RETURN_SLOW_ID, 1, 2., SHOCKWAVE_RETURN_BUFF_ID)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    private struct PolarityWaves
        group hitGroup
        integer remaining
    endstruct

    private struct ForwardWave extends array
        PolarityWaves instance
        real damage
        boolean isUpgraded

        static method OnRemove takes Shockwave sw returns boolean
            local PolarityWaves shared = thistype(sw).instance
            if shared != 0 then
                set thistype(sw).instance = 0
                set shared.remaining = shared.remaining - 1
                if shared.remaining == 0 then
                    call DeallocateGroup(shared.hitGroup)
                    set shared.hitGroup = null
                    call shared.destroy()
                endif
            endif
            set thistype(sw).isUpgraded = false
            return true
        endmethod

        static method OnFinish takes Shockwave sw returns boolean
            local Shockwave backWave
            if not thistype(sw).isUpgraded then
                return true
            endif

            set backWave = Shockwave.Create(sw.owner, sw.x, sw.y, sw.angle + 180. * bj_DEGTORAD, sw.distance)
            call backWave.SetSpeed(sw.speed)
            call backWave.SetColor(255, 100, 0, 255)
            set backWave.minRadius = sw.minRadius
            set backWave.maxRadius = sw.maxRadius
            set backWave.model = sw.model
            set ReturnWave(backWave).damage = thistype(sw).damage
            call ReturnWave.Launch(backWave)
            return true
        endmethod

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                if thistype(sw).instance != 0 then
                    if IsUnitInGroup(target, thistype(sw).instance.hitGroup) then
                        return false
                    endif
                    call GroupAddUnit(thistype(sw).instance.hitGroup, target)
                endif
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    private function LaunchWave takes unit caster, real angle, real distance, real speed, real damage, boolean isUpgraded, PolarityWaves instance returns nothing
        local Shockwave sw = Shockwave.CreateFromUnit(caster, angle, distance)
        call sw.SetSpeed(speed)
        set sw.minRadius = 150.
        set sw.maxRadius = 150.
        set sw.model = "Abilities\\Spells\\Orc\\Shockwave\\ShockwaveMissile.mdl"
        set ForwardWave(sw).instance = instance
        set ForwardWave(sw).isUpgraded = isUpgraded
        set ForwardWave(sw).damage = damage
        call ForwardWave.Launch(sw)
    endfunction

    // 同次神杖两极反转的三道波共用命中组，普通震荡波和回程不参与。
    function MagnusLaunchPolarityWaves takes unit caster, real angle returns nothing
        local PolarityWaves shared = PolarityWaves.create()
        set shared.hitGroup = AllocationGroup(357)
        set shared.remaining = 3
        call LaunchWave(caster, angle, 1000., 1050., 300., false, shared)
        call LaunchWave(caster, angle + 15. * bj_DEGTORAD, 1000., 1050., 300., false, shared)
        call LaunchWave(caster, angle - 15. * bj_DEGTORAD, 1000., 1050., 300., false, shared)
    endfunction

    function MagnusShockWaveOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 1000. + GetUnitCastRangeBonus(caster)
        local real speed = 1050.
        local boolean isUpgraded = GetSpellAbilityId() == SHOCKWAVE_SCEPTER_ABILITY_ID

        if isUpgraded then
            set distance = distance + 200.
            set speed = 1575.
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

        call LaunchWave(caster, angle, distance, speed, level * 75., isUpgraded, 0)

        set caster = null
    endfunction

endscope
