scope Geostrike

    globals
        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_SLOW_ABIL = 0
        private constant integer HY_KEY_LEVEL = 1
        private constant integer HY_KEY_EXPIRE_TIME = 0
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or LoadReal(HY, h, HY_KEY_EXPIRE_TIME) < GetGameTime() or GetUnitAbilityLevel(target, LoadInteger(HY, h, HY_KEY_SLOW_ABIL)) == 0 then
            call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_SLOW_ABIL))
            call UnitRemoveAbility(target, 'B079')
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(target), 'A40F')
            call FlushChildHashtable(HY, h)
            call DisableTrigger(trig)
            call DestroyTrigger(trig)
        else
            if ModuloInteger(GetTriggerEvalCount(trig), 2) == 1 then
                call UnitDamageTargetEx(attacker, target, 1, LoadInteger(HY, h, HY_KEY_LEVEL) * 5 + 10)
            endif
        endif
        set attacker = null
        set target = null
        set trig = null
        return false
    endfunction

    private function HasDebuff takes unit target returns boolean
        return GetUnitAbilityLevel(target, 'A3A0') == 1 or GetUnitAbilityLevel(target, 'A3A1') == 1 or GetUnitAbilityLevel(target, 'A3A2') == 1 or GetUnitAbilityLevel(target, 'A3A3') == 1 or GetUnitAbilityLevel(target, 'A3A4') == 1 or GetUnitAbilityLevel(target, 'A3A5') == 1 or GetUnitAbilityLevel(target, 'A3A6') == 1 or GetUnitAbilityLevel(target, 'A3A7') == 1
    endfunction

    private function ApplyDebuff takes unit attacker, unit target returns nothing
        local trigger trig
        local integer h
        local integer level = GetUnitAbilityLevel(attacker, 'A0N7')
        if HasDebuff(target) then
            set trig = LoadTriggerHandle(ObjectHashTable, GetHandleId(target), 'A40F')
            set h = GetHandleId(trig)
            if IsUnitType(attacker, UNIT_TYPE_RANGED_ATTACKER) and IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) == false then
                if GetUnitAbilityLevel(target, 'A3A0' - 1 + level) == 0 then
                    call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_SLOW_ABIL))
                    call UnitRemoveAbility(target, 'B079')
                    call UnitAddPermanentAbility(target, 'A3A0' - 1 + level)
                    call SaveInteger(HY, h, HY_KEY_SLOW_ABIL, 'A3A0' - 1 + level)
                endif
            else
                if GetUnitAbilityLevel(target, 'A3A4' - 1 + level) == 0 then
                    call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_SLOW_ABIL))
                    call UnitRemoveAbility(target, 'B079')
                    call UnitAddPermanentAbility(target, 'A3A4' - 1 + level)
                    call SaveInteger(HY, h, HY_KEY_SLOW_ABIL, 'A3A4' - 1 + level)
                endif
            endif
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveTriggerHandle(ObjectHashTable, GetHandleId(target), 'A40F', trig)
            call TriggerRegisterTimerEvent(trig, .5, true)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnTick))
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            if IsUnitType(attacker, UNIT_TYPE_RANGED_ATTACKER) and IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) == false then
                call UnitAddPermanentAbility(target, 'A3A0' - 1 + level)
                call SaveInteger(HY, h, HY_KEY_SLOW_ABIL, 'A3A0' - 1 + level)
            else
                call UnitAddPermanentAbility(target, 'A3A4' - 1 + level)
                call SaveInteger(HY, h, HY_KEY_SLOW_ABIL, 'A3A4' - 1 + level)
            endif
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        endif
        if Mode__BalanceOff == false and IsUnitType(attacker, UNIT_TYPE_RANGED_ATTACKER) and IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) == false then
            call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, GetGameTime() + 2)
        else
            call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, GetGameTime() + 4)
        endif
        set trig = null
    endfunction

    function GeostrikeOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'A0N7') > 0 and not IsUnitBroken(DESource) then
            call ApplyDebuff(DESource, DETarget)
        endif
    endfunction

    function GeostrikeOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("GeostrikeOnAttackHit", 4)
    endfunction

endscope
