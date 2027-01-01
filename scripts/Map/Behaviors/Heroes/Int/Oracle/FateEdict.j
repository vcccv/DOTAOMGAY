
scope FateEdict

    globals
        constant integer SKILL_INDEX_FATE_EDICT = GetHeroSKillIndexBySlot(HERO_INDEX_ORACLE, 2)
        constant integer FATE_EDICT_TARGET_BUFF_ID = 'B3KE'

        private constant integer HY_KEY_REENTRANT = 0
        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
    endglobals

    function FateEdictBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitIncDisableAttackCount(owner)
        set owner = null
    endfunction

    function FateEdictBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDecDisableAttackCount(owner)
        set owner = null
    endfunction

    function FateEdictOnInitializer takes nothing returns nothing
        call ResgiterAbilityMethodSimple(FATE_EDICT_TARGET_BUFF_ID, "FateEdictBuffOnAdd", "FateEdictBuffOnRemove")
    endfunction

    private function OnEdictUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if LoadBoolean(HY, h, HY_KEY_REENTRANT) == false then
                call SaveBoolean(HY, h, HY_KEY_REENTRANT, true)
                call UnitDamageTargetEx(GetEventDamageSource(), GetTriggerUnit(), 3, GetEventDamage() * .5)
                call SaveBoolean(HY, h, HY_KEY_REENTRANT, false)
            endif
        elseif GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call UnitRemoveAbility(target, 'A2T4')
            call UnitRemoveAbility(target, 'A3KE')
            call UnitRemoveAbility(target, 'B3KE')
            call RemoveSavedHandle(HY, GetHandleId(target), 'A2T5')
        elseif ticks > (level + 2) * 10 or GetUnitAbilityLevel(target, 'A2T4') == 0 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call UnitRemoveAbility(target, 'A2T4')
            call UnitRemoveAbility(target, 'A3KE')
            call UnitRemoveAbility(target, 'B3KE')
            call RemoveSavedHandle(HY, GetHandleId(target), 'A2T5')
        else
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
        endif
        set trig = null
        set target = null
        return false
    endfunction

    private function ApplyFateEdict takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A2T5')
        local trigger trig
        local integer h
        if HaveSavedHandle(HY, GetHandleId(target), 'A2T5') then
            set trig = LoadTriggerHandle(HY, GetHandleId(target), 'A2T5')
            set h = GetHandleId(trig)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveTriggerHandle(HY, GetHandleId(target), 'A2T5', trig)
            call TriggerRegisterTimerEvent(trig, .1, true)
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnEdictUpdate))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SetPlayerAbilityAvailable(GetOwningPlayer(target), 'A2T4', false)
        endif
        call UnitAddPermanentAbility(target, 'A3KE')
        call UnitAddPermanentAbility(target, 'A2T4')
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        set caster = null
        set target = null
        set trig = null
    endfunction

    // 命运赦令
    function FateEdictOnSpellEffect takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyFateEdict()
        endif
    endfunction

endscope
