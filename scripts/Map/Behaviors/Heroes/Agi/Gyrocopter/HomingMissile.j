scope HomingMissile

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_CUR_X = 23
        private constant integer HY_KEY_CUR_Y = 24
        private constant integer HY_KEY_TARGET_FX = 32
        private constant integer HY_KEY_MISSILE = 45
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer count = GetTriggerEvalCount(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real x
        local real y
        local real dist
        local real damage
        local real curX = GetUnitX(missile)
        local real curY = GetUnitY(missile)
        local real angle = AngleBetweenXY(curX, curY, GetUnitX(target), GetUnitY(target)) * bj_DEGTORAD
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnitShareVision(missile, GetOwningPlayer(target), false)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TARGET_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            if GetTriggerUnit() != missile then
                call KillUnit(missile)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            call UnitRemoveBuffs(missile, true, true)
        elseif count < 3 / .02 then
            call SetUnitFacing(missile, angle * bj_RADTODEG)
        else
            if count == 4 / .02 then
                call UnitShareVision(missile, GetOwningPlayer(target), true)
            endif
            call SetUnitFacing(missile, angle * bj_RADTODEG)
            set x = curX + (280 + 20 * count * .02) * .02 * Cos(angle)
            set y = curY + (280 + 20 * count * .02) * .02 * Sin(angle)
            call SetUnitPosition(missile, x, y)
            call SaveReal(HY, h, HY_KEY_CUR_X, x * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_Y, y * 1.)
            if GetDistanceBetween(x, y, GetUnitX(target), GetUnitY(target)) < 20 then
                set dist = RMinBJ(GetDistanceBetween(x, y, LoadReal(HY, h, HY_KEY_ORIGIN_X), LoadReal(HY, h, HY_KEY_ORIGIN_Y)), 1500)
                set x = LoadInteger(HY, h, HY_KEY_LEVEL)
                set damage = RMaxBJ(dist / 1500 * (125 * x), 50)
                call KillUnit(missile)
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TARGET_FX))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call UnitDamageTargetEx(caster, target, 1, damage)
                call CommonUnitAddStun(target, 2 + .2 * x, false)
            endif
        endif
        set trig = null
        set caster = null
        set target = null
        set missile = null
        return false
    endfunction

    private function LaunchMissile takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target)) * bj_DEGTORAD
        local real x = CoordinateX50(GetUnitX(caster) + 150 * Cos(angle))
        local real y = CoordinateY50(GetUnitY(caster) + 150 * Sin(angle))
        local integer level = GetUnitAbilityLevel(caster, 'A1SQ')
        local unit missile
        local integer unitTypeId
        local string indicatorModel = "effects\\Snipe Target.mdx"
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) == false and IsPlayerObserverEx(LocalPlayer) == false then
            set indicatorModel = ""
        endif
        if level == 1 then
            set unitTypeId = 'h0CG'
        elseif level == 2 then
            set unitTypeId = 'h0C1'
        elseif level == 3 then
            set unitTypeId = 'h0CF'
        elseif level == 4 then
            set unitTypeId = 'h0CH'
        endif
        set missile = CreateUnit(GetOwningPlayer(caster), unitTypeId, x, y, angle * bj_RADTODEG)
        call UnitRemoveAbility(missile, 'Amov')
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterDeathEvent(trig, missile)
        call TriggerRegisterUnitEvent(trig, missile, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, GetUnitY(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_X, GetUnitX(missile) * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, GetUnitY(missile) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_TARGET_FX, AddSpecialEffectTarget(indicatorModel, target, "overhead"))
        set trig = null
        set caster = null
        set target = null
        set missile = null
    endfunction

    function HomingMissileOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchMissile()
        endif
    endfunction

endscope
