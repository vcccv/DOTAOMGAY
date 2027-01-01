scope FlamingLasso

    globals
        private constant integer HY_KEY_DELAY_CASTER = 0
        private constant integer HY_KEY_DELAY_TARGET = 1

        private constant integer HY_KEY_HAS_SCEPTER = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_EFFECT = 32
        private constant integer HY_KEY_DURATION = 57
        private constant integer HY_KEY_LAST_X = 282
        private constant integer HY_KEY_LAST_Y = 283
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local real dist = GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target))
        local real angle
        local real duration = LoadReal(HY, h, HY_KEY_DURATION)
        local real lastX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real lastY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real nextX
        local real nextY
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(t) > R2I(20 * duration) then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call KillUnit(dummy)
            call SetUnitPathing(target, true)
            call KillTreeByCircle(GetUnitX(target), GetUnitY(target), 175)
            if hasScepter == false then
                call UnitRemoveAbility(caster, 'Abun')
            endif
        else
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
            if hasScepter and ModuloInteger(GetTriggerEvalCount(t), 20) == 0 then
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\RedDragonBreath\\RedDragonMissile.mdl", target, "chest"))
                call UnitDamageTargetEx(caster, target, 1, 50 + 25 * LoadInteger(HY, h, HY_KEY_LEVEL))
            endif
            if GetDistanceBetween(lastX, lastY, GetUnitX(caster), GetUnitY(caster)) > 400 then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call KillUnit(dummy)
                call SetUnitPathing(target, true)
                call KillTreeByCircle(GetUnitX(target), GetUnitY(target), 175)
                if hasScepter == false then
                    call UnitRemoveAbility(caster, 'Abun')
                endif
            else
                call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(caster) * 1.)
                call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(caster) * 1.)
                if dist > 300 then
                    set angle = Atan2(GetUnitY(target) - GetUnitY(caster), GetUnitX(target) - GetUnitX(caster))
                    set nextX = GetUnitX(caster) + 300 * Cos(angle)
                    set nextY = GetUnitY(caster) + 300 * Sin(angle)
                    if IsPointInRegion(TerrainCliffRegion, nextX * 1., nextY * 1.) == false then
                        call SetUnitX(target, nextX)
                        call SetUnitY(target, nextY)
                    endif
                endif
            endif
        endif
        set t = null
        set caster = null
        set target = null
        set dummy = null
        return false
    endfunction

    private function StartLasso takes unit caster, unit target returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'u00Y', GetUnitX(caster), GetUnitY(caster), 0)
        local integer level = GetUnitAbilityLevel(caster, 'A19O') + GetUnitAbilityLevel(caster, 'A1MV')
        local boolean hasScepter = GetUnitAbilityLevel(caster, 'A1MV') > 0
        if IsUnitType(caster, UNIT_TYPE_HERO) == false then
            if HaveSavedHandle(HY, GetHandleId(caster), 0) then
                set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
            endif
        endif
        if hasScepter == false then
            call UnitAddPermanentAbility(caster, 'Abun')
        endif
        call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call UnitAddPermanentAbility(dummy, 'A19N')
        call SetUnitAbilityLevel(dummy, 'A19N', level)
        call IssueTargetOrderById(dummy, 852480, target)
        call SetUnitPathing(dummy, false)
        call SetUnitPathing(target, false)
        call TriggerRegisterTimerEvent(t, .05, true)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function OnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveReal(HY, h, HY_KEY_DURATION, (2.5 + level * .5) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("Abilities\\Spells\\Human\\AerialShackles\\AerialShacklesTarget.mdl", target, "chest"))
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(caster) * 1.)
        set t = null
        set dummy = null
    endfunction

    private function OnDelayExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        call StartLasso(LoadUnitHandle(HY, h, HY_KEY_DELAY_CASTER), LoadUnitHandle(HY, h, HY_KEY_DELAY_TARGET))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set t = null
    endfunction

    function FlamingLassoOnSpellEffect takes nothing returns nothing
        local timer t = null
        local integer h
        if not UnitHasSpellShield(GetSpellTargetUnit()) and GetUnitTypeId(GetSpellTargetUnit()) != 'n00L' then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_TARGET, GetSpellTargetUnit())
            call TimerStart(t, 0, false, function OnDelayExpire)
            set t = null
        endif
    endfunction

endscope
