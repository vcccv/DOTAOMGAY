scope Malefice

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function ApplyPulse takes unit caster, unit target, integer level returns nothing
        local real damage = 10 + 15 * level
        local real stunDuration = .25 * level
        call CommonUnitAddStun(target, stunDuration, false)
        call UnitDamageTargetEx(caster, target, 1, damage)
    endfunction

    private function OnPulseExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        call ApplyPulse(caster, target, level)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartDebuff takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig
        local integer h
        local integer level = GetUnitAbilityLevel(caster, 'A0I7')
        call ApplyPulse(caster, target, level)
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(trig, 2, false)
        call TriggerAddCondition(trig, Condition(function OnPulseExpired))
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(trig, 4, false)
        call TriggerAddCondition(trig, Condition(function OnPulseExpired))
        set trig = null
        set caster = null
        set target = null
    endfunction

    function MaleficeOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartDebuff()
        endif
    endfunction

endscope
