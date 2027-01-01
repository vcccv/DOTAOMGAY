scope Shackles

    globals
        private constant integer HY_KEY_REMAINING_TIME = 0
        private constant integer HY_KEY_TICK_DAMAGE = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 3
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real remaining = LoadReal(HY, h, HY_KEY_REMAINING_TIME) - 0.1
        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST then
            call FIX(target)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif remaining <= 0 then
            call FIX(target)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call EXStopUnit(caster)
        else
            call SaveReal(HY, h, HY_KEY_REMAINING_TIME, remaining)
            call UnitDamageTargetEx(caster, target, 1, LoadReal(HY, h, HY_KEY_TICK_DAMAGE))
            if GetUnitAbilityLevel(target, 'Bdet') == 0 then
                call FAX(caster, target)
            endif
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    function ShacklesOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, 'A00P')
        local unit target = GetSpellTargetUnit()
        local real tickDamage = 0
        if level == 1 then
            set tickDamage = 4.28
        elseif level == 2 then
            set tickDamage = 5.14
        elseif level == 3 then
            set tickDamage = 5.58
        else
            set tickDamage = 6.
        endif
        call TriggerRegisterTimerEvent(trig, .1, true)
        call SaveReal(HY, h, HY_KEY_REMAINING_TIME, 2.75 + .75 * level)
        call SaveReal(HY, h, HY_KEY_TICK_DAMAGE, tickDamage)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(trig, Condition(function OnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call FAX(caster, target)
        set target = null
        set caster = null
        set trig = null
    endfunction

endscope
