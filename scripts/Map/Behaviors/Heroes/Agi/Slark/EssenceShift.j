scope EssenceShift

    globals
        private constant integer HY_KEY_BONUS_DAMAGE = 0
        private constant integer HY_KEY_ATTACKER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_ATTACKER_CLEARED = 276
        private constant integer HY_KEY_TARGET_CLEARED = 277
        private constant integer HY_KEY_STOLEN_AGI = 422
        private constant integer HY_KEY_STOLEN_STR_SLOT = 423
        private constant integer HY_KEY_STOLEN_INT_SLOT = 424
    endglobals

    private function OnStackExpire takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer agi = LoadInteger(HY, h, HY_KEY_STOLEN_AGI)
        local integer str = LoadInteger(HY, h, HY_KEY_STOLEN_STR_SLOT)
        local integer int = LoadInteger(HY, h, HY_KEY_STOLEN_INT_SLOT)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if LoadBoolean(HY, h, HY_KEY_ATTACKER_CLEARED) == false and GetTriggerUnit() == attacker then
                call SaveBoolean(HY, h, HY_KEY_ATTACKER_CLEARED, true)
                call SetHeroAgi(attacker, GetHeroAgi(attacker, false) - agi - str - int, true)
                call SaveInteger(OtherHashTable, GetHandleId(attacker), 31, LoadInteger(OtherHashTable, GetHandleId(attacker), 31) - agi - str - int)
                call SetAbilitydataD(attacker, 'QP1F', LoadInteger(OtherHashTable, GetHandleId(attacker), 31))
                if LoadInteger(HY, h, HY_KEY_BONUS_DAMAGE) > 0 then
                    call UnitSubStateBonus(attacker, LoadInteger(HY, h, HY_KEY_BONUS_DAMAGE), UNIT_BONUS_ATTACK_DAMAGE)
                endif
            elseif LoadBoolean(HY, h, HY_KEY_TARGET_CLEARED) == false and GetTriggerUnit() == target then
                call SaveBoolean(HY, h, HY_KEY_TARGET_CLEARED, true)
                call SetHeroAgi(target, GetHeroAgi(target, false) + agi, true)
                call SetHeroStr(target, GetHeroStr(target, false) + str, true)
                call SetHeroInt(target, GetHeroInt(target, false) + int, true)
            endif
        else
            if LoadBoolean(HY, h, HY_KEY_ATTACKER_CLEARED) == false then
                call SaveBoolean(HY, h, HY_KEY_ATTACKER_CLEARED, true)
                call SetHeroAgi(attacker, GetHeroAgi(attacker, false) - agi - str - int, true)
                call SaveInteger(OtherHashTable, GetHandleId(attacker), 31, LoadInteger(OtherHashTable, GetHandleId(attacker), 31) - agi - str - int)
                call SetAbilitydataD(attacker, 'QP1F', LoadInteger(OtherHashTable, GetHandleId(attacker), 31))
                if LoadInteger(HY, h, HY_KEY_BONUS_DAMAGE) > 0 then
                    call UnitSubStateBonus(attacker, LoadInteger(HY, h, HY_KEY_BONUS_DAMAGE), UNIT_BONUS_ATTACK_DAMAGE)
                endif
            endif
            if LoadBoolean(HY, h, HY_KEY_TARGET_CLEARED) == false then
                call SaveBoolean(HY, h, HY_KEY_TARGET_CLEARED, true)
                call SetHeroAgi(target, GetHeroAgi(target, false) + agi, true)
                call SetHeroStr(target, GetHeroStr(target, false) + str, true)
                call SetHeroInt(target, GetHeroInt(target, false) + int, true)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set attacker = null
        set target = null
        return false
    endfunction

    private function StealAttributes takes unit attacker, unit target returns nothing
        local trigger trig
        local integer h
        local integer agi = IMinBJ(GetHeroAgi(target, false) - 1, 1)
        local integer str = IMinBJ(GetHeroStr(target, false) - 1, 1)
        local integer int = IMinBJ(GetHeroInt(target, false) - 1, 1)
        local integer hitCycle = LoadInteger(ObjectHashTable, GetHandleId(attacker), EssenceShiftHash) + 1
        if hitCycle > 3 then
            set hitCycle = 1
        endif
        call SaveInteger(ObjectHashTable, GetHandleId(attacker), EssenceShiftHash, hitCycle)
        if (not Mode__BalanceOff and (hitCycle < 3 or IsUnitIdType(GetUnitTypeId(attacker), UNIT_TYPE_RANGED_ATTACKER) == false)) or Mode__BalanceOff then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SetHeroAgi(attacker, GetHeroAgi(attacker, false) + agi + str + int, true)
            call SaveInteger(OtherHashTable, GetHandleId(attacker), 31, LoadInteger(OtherHashTable, GetHandleId(attacker), 31) + agi + str + int)
            call SetAbilitydataD(attacker, 'QP1F', LoadInteger(OtherHashTable, GetHandleId(attacker), 31))
            if GetHeroMainAttributesType(attacker) != HERO_ATTRIBUTE_AGI then
                call UnitAddStateBonus(attacker, agi + str + int, UNIT_BONUS_ATTACK_DAMAGE)
                call SaveInteger(HY, h, HY_KEY_BONUS_DAMAGE, agi + str + int)
            endif
            call SetHeroAgi(target, GetHeroAgi(target, false) - agi, true)
            call SetHeroStr(target, GetHeroStr(target, false) - str, true)
            call SetHeroInt(target, GetHeroInt(target, false) - int, true)
            call SaveInteger(HY, h, HY_KEY_STOLEN_AGI, agi)
            call SaveInteger(HY, h, HY_KEY_STOLEN_STR_SLOT, str)
            call SaveInteger(HY, h, HY_KEY_STOLEN_INT_SLOT, int)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveBoolean(HY, h, HY_KEY_ATTACKER_CLEARED, false)
            call SaveBoolean(HY, h, HY_KEY_TARGET_CLEARED, false)
            call TriggerRegisterTimerEvent(trig, 20 * GetUnitAbilityLevel(attacker, 'A1HR'), false)
            call TriggerRegisterDeathEvent(trig, attacker)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnStackExpire))
            set trig = null
        endif
    endfunction

    private function OnDelayedSteal takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetTriggerEventId() != EVENT_WIDGET_DEATH then
            call StealAttributes(attacker, target)
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set attacker = null
        set target = null
        return false
    endfunction

    private function ScheduleSteal takes unit attacker, unit target returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .01, false)
        call TriggerAddCondition(trig, Condition(function OnDelayedSteal))
        call TriggerRegisterDeathEvent(trig, attacker)
        call TriggerRegisterDeathEvent(trig, target)
        call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        set trig = null
    endfunction

    function EssenceShiftOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'A1HR') > 0 and IsUnitType(DETarget, UNIT_TYPE_HERO) and not IsUnitBroken(DESource) then
            call ScheduleSteal(DESource, DETarget)
        endif
    endfunction

    function EssenceShiftOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("EssenceShiftOnAttack", 3)
    endfunction

endscope
