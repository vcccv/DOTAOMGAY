
scope Waveform

    globals
        constant integer SKILL_INDEX_WAVE_FORM = GetHeroSKillIndexBySlot(HERO_INDEX_MORPHLING, 1)
        private constant key WAVEFORM_COUNT
    endglobals

    private struct MorphlingWave extends array

        real damage
        integer data

        static method OnRemove takes Shockwave sw returns boolean
            local real x = CoordinateX50(sw.x)
            local real y = CoordinateY50(sw.y)
            if not IsUnitType(sw.owner, UNIT_TYPE_HERO) then
                return false
            endif
            if IsUnitType(sw.owner, UNIT_TYPE_HERO) then
                call UnitDecCantSelectCount(sw.owner)
                call UnitDecHideByColorCount(sw.owner)
                call UnitDecNoPathingCount(sw.owner)
                call UnitDecInvulnerableCount(sw.owner)
            endif

            set x = MHUnit_ModifyPositionX(sw.owner, x, y)
            set y = MHUnit_ModifyPositionY(sw.owner, x, y)
            call SetUnitX(sw.owner, x)
            call SetUnitY(sw.owner, y)
            return false
        endmethod

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitDamageTargetEx(sw.owner, target, 1, thistype(sw).damage)
            endif
            return false
        endmethod

        static method OnPeriod takes Shockwave sw returns boolean
            local real x = CoordinateX50(sw.x)
            local real y = CoordinateY50(sw.y)
            call SetUnitX(sw.owner, x)
            call SetUnitY(sw.owner, y)
            if thistype(sw).data == 1 then
                call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", x, y))
                set thistype(sw).data = 0
            endif
            set thistype(sw).data = thistype(sw).data + 1
            // 存在被生命移除击杀的可能性
            if not IsUnitType(sw.owner, UNIT_TYPE_HERO) and not UnitAlive(sw.owner) then
                return true
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    // 波浪形态
    function WaveformOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance

        if target == null then
            set tx = GetSpellTargetX()
            set ty = GetSpellTargetY()
        else
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            set target = null
        endif
        set angle = RadianBetweenXY(x, y, tx, ty)
        set distance = GetDistanceBetween(x, y, tx, ty)
        set sw = Shockwave.CreateFromUnit(caster, angle, distance)
        call sw.SetSpeed(1250.)
        set sw.minRadius = 200.
        set sw.maxRadius = 200.
        set MorphlingWave(sw).damage = 25. + 75. * level
        call MorphlingWave.Launch(sw)

        if IsUnitType(caster, UNIT_TYPE_HERO) then
            call UnitIncInvulnerableCount(caster)
            call UnitIncNoPathingCount(caster)
            call UnitIncCantSelectCount(caster)
            call UnitIncHideByColorCount(caster)

            call ShowUnit(caster, false)
            call ShowUnit(caster, true)
            call SelectUnitAddForPlayer(caster, GetOwningPlayer(caster))
        endif

        set caster = null
    endfunction

endscope
