scope DeathWard

    globals
        private constant integer HY_KEY_CASTER = 2
    endglobals

    private function OnEndChannel takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            call EXStopUnit(caster)
        endif
        set caster = null
        set trig = null
        return false
    endfunction

    function DeathWardOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_FINISH)
        call TriggerRegisterTimerEvent(trig, 10, false)
        call TriggerAddCondition(trig, Condition(function OnEndChannel))
        call FVO(caster, false)
        set trig = null
        set caster = null
    endfunction

    private function OnSummonWard takes nothing returns boolean
        if GetUnitTypeId(GetSummonedUnit()) == 'o000' or GetUnitTypeId(GetSummonedUnit()) == 'o001' or GetUnitTypeId(GetSummonedUnit()) == 'o00A' or GetUnitTypeId(GetSummonedUnit()) == 'o00X' then
            call StartTimedUnitFlag(GetSummoningUnit(), 4265, 8)
        endif
        return false
    endfunction

    function DeathWardOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function OnSummonWard))
        set trig = null
    endfunction

endscope
