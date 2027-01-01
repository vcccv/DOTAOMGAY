scope Duel

    //***************************************************************************
    //*
    //*  决斗
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DUEL = GetHeroSKillIndexBySlot(HERO_INDEX_LEGION_COMMANDER, 4)

        private constant integer HY_KEY_IS_UPGRADED = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_END_TIME = 442

        private constant integer HY_KEY_TIMER_CASTER = 0
        private constant integer HY_KEY_TIMER_TARGET = 1
    endglobals

    private function AwardDuelVictory takes unit winner, integer level, unit loser returns nothing
        local integer playerH

        if IsUnitType(loser, UNIT_TYPE_HERO) then
            set playerH = GetHandleId(GetOwningPlayer(winner))
            call SaveInteger(OtherHashTable, playerH, 'DUEL', LoadInteger(OtherHashTable, playerH, 'DUEL') + 1)
            call SaveInteger(OtherHashTable, playerH, 'DDUE', LoadInteger(OtherHashTable, playerH, 'DDUE') + 6 + 4 * level)
            call CommonTextTag(GetUnitName(winner) + " 获得了胜利!!", 5, winner, .03, 255, 0, 0, 255)
            call UnitUpdateCommonAttackDamageBonus(winner)
        endif
    endfunction

    private function OnDuelUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real endTime = LoadReal(HY, h, HY_KEY_END_TIME)
        local unit winner

        if GetTriggerEvalCount(trig) == 1 then
            if LoadBoolean(HY, h, HY_KEY_IS_UPGRADED) then
                call BWR(caster, 'B467', 9999)
                call BWR(target, 'B467', 9999)
                call UnitAddAbilityToTimed(caster, 'A467', 1, 9999, 'B467')
                call UnitAddAbilityToTimed(target, 'A467', 1, 9999, 'B467')
            else
                call BWR(caster, 'B467', .75 * level + 3.25)
                call BWR(target, 'B467', .75 * level + 3.25)
                call UnitAddAbilityToTimed(caster, 'A467', 1, .75 * level + 3.25, 'B467')
                call UnitAddAbilityToTimed(target, 'A467', 1, .75 * level + 3.25, 'B467')
            endif
        endif

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or endTime < GetGameTime() or GetUnitDistanceEx(caster, target) > 2000 then
            if GetTriggerEventId() == EVENT_WIDGET_DEATH then
                if GetTriggerUnit() == caster then
                    set winner = target
                else
                    set winner = caster
                endif
                call AwardDuelVictory(winner, level, GetTriggerUnit())
                set winner = null
            endif
            call SaveBoolean(HY, GetHandleId(LoadTriggerHandle(HY, GetHandleId(caster), 'STFU')), 'SLDR', true)
            call SaveBoolean(HY, GetHandleId(LoadTriggerHandle(HY, GetHandleId(target), 'STFU')), 'SLDR', true)
            call UnitRemoveAbility(caster, 'A467')
            call UnitRemoveAbility(caster, 'B467')
            call UnitRemoveAbility(target, 'A467')
            call UnitRemoveAbility(target, 'B467')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call SetUnitPathing(caster, true)
            call SetUnitPathing(target, true)
        elseif GetIssuedOrderId() != 851973 then
            call SetUnitPathing(caster, false)
            call SetUnitPathing(target, false)
            call DisableTrigger(trig)
            call IssueTargetOrderById(caster, 851983, target)
            call IssueTargetOrderById(target, 851983, caster)
            call EnableTrigger(trig)
        else
            if GetUnitAbilityLevel(caster, 'Abun') > 0 then
                call UnitRemoveAbility(caster, 'NOAT')
                call UnitRemoveAbility(caster, 'Abun')
            endif
            if GetUnitAbilityLevel(target, 'Abun') > 0 then
                call UnitRemoveAbility(target, 'NOAT')
                call UnitRemoveAbility(target, 'Abun')
            endif
        endif

        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartDuel takes unit caster, unit target returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A2CI') + GetUnitAbilityLevel(caster, 'A38C')
        local trigger trig
        local integer h
        local boolean isUpgraded = GetUnitAbilityLevel(caster, 'A38C') > 0

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        call SetUnitPathing(caster, false)
        call SetUnitPathing(target, false)
        call IssueTargetOrderById(caster, 851983, target)
        call IssueTargetOrderById(target, 851983, caster)

        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        if isUpgraded then
            call SaveReal(HY, h, HY_KEY_END_TIME, (GetGameTime() + 9999) * 1.)
            call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, true)
        else
            call SaveReal(HY, h, HY_KEY_END_TIME, (GetGameTime() + .75 * level + 3.25) * 1.)
        endif

        call TriggerAddCondition(trig, Condition(function OnDuelUpdate))
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerRegisterTimerEvent(trig, .01, false)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_ISSUED_ORDER)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_ORDER)

        set trig = null
    endfunction

    private function OnStartTimer takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)

        call StartDuel(LoadUnitHandle(HY, h, HY_KEY_TIMER_CASTER), LoadUnitHandle(HY, h, HY_KEY_TIMER_TARGET))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
    endfunction

    function DuelOnSpellEffect takes nothing returns nothing
        local timer tm
        local integer h

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(HY, h, HY_KEY_TIMER_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TIMER_TARGET, GetSpellTargetUnit())
            call TimerStart(tm, 0, false, function OnStartTimer)
            set tm = null
        endif
    endfunction

endscope
