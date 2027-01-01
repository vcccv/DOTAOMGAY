scope Flamebreak

    globals
        private unit enumCaster = null
        private integer enumLevel = 0
        private real impactX = 0.
        private real impactY = 0.

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_EFFECT = 32
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_STEP = 138

        private constant integer HY_KEY_BURN_CASTER = 0
        private constant integer HY_KEY_BURN_TARGET = 1
        private constant integer HY_KEY_BURN_TICKS = 0
        private constant integer HY_KEY_BURN_DAMAGE = 0
    endglobals

    private function OnKnockbackTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real step = LoadReal(HY, h, HY_KEY_STEP)
        local real x1 = LoadReal(HY, h, HY_KEY_X)
        local real y1 = LoadReal(HY, h, HY_KEY_Y)
        local real x2
        local real y2
        local real x
        local real y
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(t) > 10 then
            call KillTreeByCircle(GetUnitX(target), GetUnitY(target), 200)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif target != Roshan then
            set x2 = x1 + step * Cos(angle)
            set y2 = y1 + step * Sin(angle)
            if IsPointInRegion(TerrainCliffRegion, x2 * 1., y2 * 1.) == false then
                call SaveReal(HY, h, HY_KEY_X, x2 * 1.)
                call SaveReal(HY, h, HY_KEY_Y, y2 * 1.)
                set x = x2
                set y = y2
            else
                set x = x1
                set y = y1
            endif
            if IsUnitType(target, UNIT_TYPE_HERO) then
                call SetUnitPosition(target, x, y)
            else
                call SetUnitX(target, x)
                call SetUnitY(target, y)
            endif
        endif
        set t = null
        set target = null
        return false
    endfunction

    private function OnBurnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local integer remaining = LoadInteger(HY, h, HY_KEY_BURN_TICKS)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_BURN_TARGET)
        if remaining == 1 or IsUnitDeath(target) or GetUnitAbilityLevel(target, 'A37T') == 0 then
            if GetUnitAbilityLevel(target, 'A37T') != 0 then
                call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_BURN_CASTER), target, 1, LoadReal(HY, h, HY_KEY_BURN_DAMAGE))
            endif
            call UnitRemoveAbility(target, 'A37T')
            call UnitRemoveAbility(target, 'B37T')
            call FlushChildHashtable(HY, h)
            call PauseTimer(t)
            call DestroyTimer(t)
        else
            call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_BURN_CASTER), target, 1, LoadReal(HY, h, HY_KEY_BURN_DAMAGE))
            call SaveInteger(HY, h, HY_KEY_BURN_TICKS, remaining - 1)
        endif
        set t = null
        set target = null
    endfunction

    private function StartBurn takes unit caster, unit target returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        call SaveUnitHandle(HY, h, HY_KEY_BURN_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_BURN_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_BURN_TICKS, enumLevel + 2)
        call UnitAddPermanentAbility(target, 'A37T')
        call SaveReal(HY, h, HY_KEY_BURN_DAMAGE, enumLevel * 5 + 20)
        call TimerStart(t, 1, true, function OnBurnTick)
        set t = null
    endfunction

    private function OnImpactEnum takes nothing returns nothing
        local unit caster = enumCaster
        local unit target = GetEnumUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, .03, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function OnKnockbackTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_ANGLE, Atan2(GetUnitY(target) - impactY, GetUnitX(target) - impactX) * 1.)
        call SaveReal(HY, h, HY_KEY_STEP, (RMaxBJ(400 - GetDistanceBetween(impactX, impactY, GetUnitX(target), GetUnitY(target)), 10) / 10) * 1.)
        call SaveReal(HY, h, HY_KEY_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_Y, GetUnitY(target) * 1.)
        call StartBurn(caster, target)
        set caster = null
        set target = null
        set t = null
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, 20 + enumLevel * 40)
    endfunction

    private function OnMissileTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local group g = null
        local real x = GetUnitX(missile)
        local real y = GetUnitY(missile)
        local real targetX = LoadReal(HY, h, HY_KEY_X)
        local real targetY = LoadReal(HY, h, HY_KEY_Y)
        set x = CoordinateX50(x + 36 * Cos(angle))
        set y = CoordinateY50(y + 36 * Sin(angle))
        call SetUnitX(missile, x)
        call SetUnitY(missile, y)
        set TempUnit = missile
        if GetDistanceBetween(x, y, targetX, targetY) < 40 or GetTriggerEvalCount(t) > 100 then
            set x = targetX
            set y = targetY
            set enumCaster = caster
            set enumLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
            set impactX = x
            set impactY = y
            set g = AllocationGroup(306)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, x, y, 375, Condition(function FilterNonMagicImmuneLivingEnemy))
            call ForGroup(g, function OnImpactEnum)
            call KillUnit(missile)
            call DeallocateGroup(g)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif
        set t = null
        set missile = null
        set caster = null
        set g = null
        return false
    endfunction

    function FlamebreakOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real angle = Atan2(y - GetUnitY(caster), x - GetUnitX(caster))
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A19V')
        local unit missile = CreateUnit(GetOwningPlayer(caster), 'h0ED', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, missile)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call TriggerRegisterTimerEvent(t, .04, true)
        call TriggerAddCondition(t, Condition(function OnMissileTick))
        set caster = null
        set missile = null
        set t = null
    endfunction

endscope
