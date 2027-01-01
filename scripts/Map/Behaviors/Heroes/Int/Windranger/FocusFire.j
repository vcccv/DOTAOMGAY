scope FocusFire

    //***************************************************************************
    //*
    //*  集中火力
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_IS_SCEPTER = 15
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_DAMAGE_REDUCTION = 193
        private constant integer HY_KEY_STATE = 361
        private constant integer HY_KEY_ACTIVE_TRIGGER = 'trig'
    endglobals

    private function FocusFireOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real damageReduction = LoadReal(HY, h, HY_KEY_DAMAGE_REDUCTION)
        local boolean isScepter = LoadBoolean(HY, h, HY_KEY_IS_SCEPTER)

        if GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
            if GetAttacker() == caster and GetTriggerUnit() == target then
                call DestroyEffect(AddSpecialEffectTarget("effects\\Tornado.mdx", caster, "hand,left"))
                call DestroyEffect(AddSpecialEffectTarget("effects\\Tornado.mdx", caster, "hand,right"))
                if GetUnitAbilityLevel(caster, 'A12R') == 0 then
                    call UnitAddPermanentAbility(caster, 'A12R')
                    call UnitMakeAbilityPermanent(caster, true, 'A12S')
                    call UnitMakeAbilityPermanent(caster, true, 'A12Q')
                endif
            elseif GetAttacker() == caster and GetTriggerUnit() != target then
                call UnitRemoveAbility(caster, 'A12R')
                call UnitRemoveAbility(caster, 'B09X')
                call UnitRemoveAbility(caster, 'A1FK')
                call UnitRemoveAbility(caster, 'A1FL')
                call UnitRemoveAbility(caster, 'A1FJ')
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == caster and isScepter == false and FK then
                call SetWidgetLife(target, GetWidgetLife(target) + damageReduction * GetEventDamage())
            endif
        else
            call UnitRemoveAbility(caster, 'A12R')
            call UnitRemoveAbility(caster, 'B09X')
            call RemoveSavedHandle(HY, GetHandleId(caster), HY_KEY_ACTIVE_TRIGGER)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call UnitRemoveAbility(caster, 'A1FK')
            call UnitRemoveAbility(caster, 'A1FL')
            call UnitRemoveAbility(caster, 'A1FJ')
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartFocusFire takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t
        local integer h
        local integer casterHandle = GetHandleId(caster)
        local integer level = GetUnitAbilityLevel(caster, 'A12P')
        local real damageReduction = 0.6 - level * 0.1
        local boolean isScepter = false

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if HaveSavedHandle(HY, casterHandle, HY_KEY_ACTIVE_TRIGGER) then
            set t = LoadTriggerHandle(HY, casterHandle, HY_KEY_ACTIVE_TRIGGER)
            call FlushChildHashtable(HY, GetHandleId(t))
            call DestroyTrigger(t)
        endif

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call UnitRemoveAbility(caster, 'A12R')
        call UnitRemoveAbility(caster, 'B09X')
        if level == 0 then
            set isScepter = true
            set level = GetUnitAbilityLevel(caster, 'A1D6')
            set damageReduction = 0.6 - level * 0.15
        endif

        call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A12R', false)
        call UnitAddPermanentAbility(caster, 'A12R')
        call UnitMakeAbilityPermanent(caster, true, 'A12S')
        call UnitMakeAbilityPermanent(caster, true, 'A12Q')
        call IssueTargetOrderById(caster, 851983, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveBoolean(HY, h, HY_KEY_IS_SCEPTER, isScepter)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_DAMAGE_REDUCTION, damageReduction * 1.)
        call SaveInteger(HY, h, HY_KEY_STATE, 0)
        call SaveTriggerHandle(HY, casterHandle, HY_KEY_ACTIVE_TRIGGER, t)
        call TriggerRegisterTimerEvent(t, 20, false)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function FocusFireOnEvent))

        set caster = null
        set target = null
        set t = null
    endfunction

    function FocusFireOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartFocusFire()
        endif
    endfunction

endscope
