scope Spit

    globals
        constant integer SKILL_INDEX_SPIT = GetHeroSKillIndexBySlot(HERO_INDEX_CHAOS_KOTO_BEAST, 1)

        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_REDUCED_STR = 0
        private constant integer HY_KEY_REDUCED_AGI = 1
        private constant integer HY_KEY_REDUCED_INT = 2
    endglobals

    private function OnDebuffTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(t) == 60 or GetUnitAbilityLevel(target, 'A3K6') == 0 then
            call SetHeroStr(target, GetHeroStr(target, false) + LoadInteger(HY, h, HY_KEY_REDUCED_STR), true)
            call SetHeroAgi(target, GetHeroAgi(target, false) + LoadInteger(HY, h, HY_KEY_REDUCED_AGI), true)
            call SetHeroInt(target, GetHeroInt(target, false) + LoadInteger(HY, h, HY_KEY_REDUCED_INT), true)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif
        set target = null
        set t = null
        return false
    endfunction

    private function OnHit takes unit caster, unit target, integer level returns nothing
        local trigger t = null
        local integer reducedStr
        local integer reducedAgi
        local integer reducedInt
        local integer h
        if IsUnitType(target, UNIT_TYPE_HERO) then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, .2, true)
            call TriggerRegisterDeathEvent(t, target)
            set reducedStr = IMinBJ(GetHeroStr(target, false) - 1, level * 2)
            set reducedAgi = IMinBJ(GetHeroAgi(target, false) - 1, level * 2)
            set reducedInt = IMinBJ(GetHeroInt(target, false) - 1, level * 2)
            call SetHeroStr(target, GetHeroStr(target, false) - reducedStr, true)
            call SetHeroAgi(target, GetHeroAgi(target, false) - reducedAgi, true)
            call SetHeroInt(target, GetHeroInt(target, false) - reducedInt, true)
            call TriggerAddCondition(t, Condition(function OnDebuffTick))
            call UnitAddAbilityToTimed(target, 'A3K6', 1, 12, 'B3K6')
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, h, HY_KEY_REDUCED_STR, reducedStr)
            call SaveInteger(HY, h, HY_KEY_REDUCED_AGI, reducedAgi)
            call SaveInteger(HY, h, HY_KEY_REDUCED_INT, reducedInt)
            set t = null
        endif
        call UnitDamageTargetEx(caster, target, 3, 50 + 25 * level)
    endfunction

    private struct SpitWave extends array
        integer level

        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if UnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call OnHit(sw.owner, target, thistype(sw).level)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function SpitOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local real angle
        local Shockwave sw
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 700. + GetUnitCastRangeBonus(caster)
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
        call sw.SetSpeed(1500.)
        set sw.minRadius = 175.
        set sw.maxRadius = 250.
        set sw.model = "effects\\DeathFumesBreath.mdx"
        set SpitWave(sw).level = level
        call SpitWave.Launch(sw)
        set caster = null
    endfunction

endscope
