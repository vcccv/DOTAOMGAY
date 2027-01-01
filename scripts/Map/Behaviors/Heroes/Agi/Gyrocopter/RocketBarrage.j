scope RocketBarrage

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_DUMMY = 19
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(trig) > 3 / .05 then
            call UnitRemoveAbility(caster, 'A1SP')
            call KillUnit(dummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
            call SetUnitFlyHeight(dummy, GetUnitFlyHeight(caster), 0)
        endif
        set trig = null
        set caster = null
        set dummy = null
        return false
    endfunction

    function RocketBarrageOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        call TGV(10)
        call UnitAddPermanentAbility(dummy, 'A1SP')
        call SetUnitAbilityLevel(dummy, 'A1SP', GetUnitAbilityLevel(caster, 'A1SO'))
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        set trig = null
        set dummy = null
        set caster = null
    endfunction

endscope
