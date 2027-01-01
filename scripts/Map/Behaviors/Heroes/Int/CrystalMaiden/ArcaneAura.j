scope ArcaneAura

    globals
        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetHandleId(owner) > 0 then
            if GetWidgetLife(owner) > 1 then
                call SetUnitState(owner, UNIT_STATE_MANA, GetUnitState(owner, UNIT_STATE_MANA) + level * .1 + .1)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    function ArcaneAuraOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'AHab')
        local trigger trig
        local integer h
        if HaveSavedHandle(HY, GetHandleId(owner), 'AHab') then
            set trig = LoadTriggerHandle(HY, GetHandleId(owner), 'AHab')
            set h = GetHandleId(trig)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call FlushChildHashtable(HY, h)
            call SaveTriggerHandle(HY, GetHandleId(owner), 'AHab', trig)
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call TriggerRegisterTimerEvent(trig, .2, true)
            call TriggerAddCondition(trig, Condition(function OnTick))
        endif
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        set trig = null
        set owner = null
    endfunction

endscope
