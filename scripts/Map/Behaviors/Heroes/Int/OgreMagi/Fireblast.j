scope Fireblast

    //***************************************************************************
    //*
    //*  火焰爆轰
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_CASTER = 1
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    private function FireblastOnTargetDamaged takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == LoadUnitHandle(HY, h, HY_KEY_DUMMY) then
                call CommonUnitAddStun(GetTriggerUnit(), 1.5, false)
                call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_CASTER), GetTriggerUnit(), 1, 15 + 65 * LoadReal(HY, h, HY_KEY_LEVEL))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        return false
    endfunction

    private function CastFireblast takes nothing returns nothing
        local trigger t = null
        local integer h
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        call UnitAddAbility(dummy, 'A42E')
        if IssueTargetOrderById(dummy, 852095, target) then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 5, false)
            call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
            call TriggerAddCondition(t, Condition(function FireblastOnTargetDamaged))
            call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveReal(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()) * 1.)
        endif

        set t = null
        set dummy = null
        set caster = null
        set target = null
    endfunction

    function FireblastOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call CastFireblast()
        endif
    endfunction

endscope
