scope PhaseShift

    //***************************************************************************
    //*
    //*  相位转移
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_PHASE_SHIFT = GetHeroSKillIndexBySlot(HERO_INDEX_PUCK, 3)

        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_START_X = 6
        private constant integer HY_KEY_START_Y = 7
        private constant integer HY_KEY_TICK_COUNT = 28
        private constant integer HT_KEY_CASTER = 0
    endglobals

    private function PhaseShiftOnUpdate takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level
        local integer tickCount
        local integer maxTicks

        if (GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER and GetIssuedOrderId() != 852514) or GetTriggerEventId() == EVENT_UNIT_ISSUED_POINT_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnitDecInvulnerableCount(caster)
            call UnitRemoveAbility(caster, 'A04R')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set level = LoadInteger(HY, h, HY_KEY_LEVEL)
            set maxTicks = 3 * level
            if level == 4 then
                set maxTicks = maxTicks + 1
            endif
            set tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT) + 1
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
            // 如果受到强制位移>125则会中断相位转移
            if tickCount > maxTicks or GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), LoadReal(HY, h, HY_KEY_START_X), LoadReal(HY, h, HY_KEY_START_Y)) > 125 then
                call UnitDecInvulnerableCount(caster)
                call UnitRemoveAbility(caster, 'A04R')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        endif

        set t = null
        set caster = null
        return false
    endfunction

    private function PhaseShiftOnAddHideAbility takes nothing returns nothing
        local timer t = GetExpiredTimer()
        call UnitAddAbility(LoadUnitHandle(ObjectHashTable, GetHandleId(t), HT_KEY_CASTER), 'A04R')
        call DestroyTimerAndFlushHT_P(t)
        set t = null
    endfunction

    function PhaseShiftOnSpellEffect takes nothing returns nothing
        local timer delayTimer = CreateTimer()
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call SaveUnitHandle(ObjectHashTable, GetHandleId(delayTimer), HT_KEY_CASTER, caster)
        call TimerStart(delayTimer, 0, false, function PhaseShiftOnAddHideAbility)

        call UnitIncInvulnerableCount(caster)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A0SB'))
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)
        call SaveReal(HY, h, HY_KEY_START_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, GetUnitY(caster) * 1.)
        call TriggerRegisterTimerEvent(t, 0.25, true)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_ISSUED_ORDER)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function PhaseShiftOnUpdate))

        set t = null
        set caster = null
        set delayTimer = null
    endfunction

    private function PhaseShiftOnDisableAutoCastExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call IssueImmediateOrderById(caster, 852516)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set caster = null
        return false
    endfunction

    private function DisablePhaseShiftAutoCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(t, 0, false)
        call TriggerAddCondition(t, Condition(function PhaseShiftOnDisableAutoCastExpire))

        set t = null
        set caster = null
    endfunction

    private function PhaseShiftOnOrder takes nothing returns boolean
        if GetIssuedOrderId() == 852514 and not IsUnitIllusion(GetTriggerUnit()) then
            call PhaseShiftOnSpellEffect()
        elseif GetIssuedOrderId() == 852515 then
            call DisablePhaseShiftAutoCast()
        endif
        return false
    endfunction

    function PhaseShiftOnInit takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(t, Condition(function PhaseShiftOnOrder))
        set t = null
    endfunction

endscope
