
scope Morph

    globals
        constant integer SKILL_INDEX_MORPH = GetHeroSKillIndexBySlot(HERO_INDEX_MORPHLING, 3)
        constant integer ATTRIBUTESHIFT_STRENGTH_GAIN_ABILITY_ID = 'A0KW'
        constant integer ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID = 'A0KX'

        private constant integer MIN_BASE_STAT = 5
        private constant integer HY_KEY_OWNER = 14
        private constant integer HY_KEY_MANA_COST = 0
        private constant integer HY_KEY_SHIFT_TRIG = 226
        private constant integer HY_KEY_LAST_ORDER = 227
    endglobals

    private function ShiftAttributes takes unit owner, integer toAgility, real manaCost returns nothing
        local integer agi = GetHeroAgi(owner, false)
        local integer str = GetHeroStr(owner, false)
        local real mp = GetUnitState(owner, UNIT_STATE_MANA)
        if toAgility == 0 then
            if mp >= manaCost and agi - LoadInteger(OtherHashTable, GetHandleId(owner), 31) > 2 and IsUnitDeath(owner) == false and agi > MIN_BASE_STAT then
                call SetUnitState(owner, UNIT_STATE_MANA, mp - manaCost)
                call SetHeroAgi(owner, agi - 2, true)
                call SetHeroStr(owner, str + 2, true)
            endif
        elseif toAgility == 1 then
            if mp >= manaCost and str - LoadInteger(OtherHashTable, GetHandleId(owner), 30) - LoadInteger(OtherHashTable, GetHandleId(owner), 'ARML') > 4 and IsUnitDeath(owner) == false and str > MIN_BASE_STAT then
                call SetUnitState(owner, UNIT_STATE_MANA, mp - manaCost)
                call SetHeroAgi(owner, agi + 2, true)
                call SetHeroStr(owner, str - 2, true)
            endif
        endif
    endfunction

    private function OnShiftAgilityTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        call ShiftAttributes(owner, 1, LoadReal(HY, h, HY_KEY_MANA_COST))
        set trig = null
        set owner = null
        return false
    endfunction

    private function OnShiftStrengthTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        call ShiftAttributes(owner, 0, LoadReal(HY, h, HY_KEY_MANA_COST))
        set trig = null
        set owner = null
        return false
    endfunction

    private function OnOrderIssued takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        local trigger shiftTrig = LoadTriggerHandle(HY, h, HY_KEY_SHIFT_TRIG)
        local integer level = GetUnitAbilityLevel(owner, ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID)
        local real interval = 1. / level
        if level == 4 then
            set interval = .2
        endif
        if GetIssuedOrderId() == 852549 then
            if shiftTrig != null then
                call FlushChildHashtable(HY, GetHandleId(shiftTrig))
                call DestroyTrigger(shiftTrig)
            endif
            set shiftTrig = CreateTrigger()
            call TriggerRegisterTimerEvent(shiftTrig, interval, true)
            call TriggerAddCondition(shiftTrig, Condition(function OnShiftAgilityTick))
            call SaveUnitHandle(HY, GetHandleId(shiftTrig), HY_KEY_OWNER, owner)
            call SaveReal(HY, GetHandleId(shiftTrig), HY_KEY_MANA_COST, 30. * interval)
            call SaveTriggerHandle(HY, h, HY_KEY_SHIFT_TRIG, shiftTrig)
            call SaveInteger(HY, h, HY_KEY_LAST_ORDER, GetIssuedOrderId())
            call UnitAddAbility(owner, 'A22L')
            call UnitRemoveAbility(owner, 'A22T')
        elseif GetIssuedOrderId() == 852546 then
            if shiftTrig != null then
                call FlushChildHashtable(HY, GetHandleId(shiftTrig))
                call DestroyTrigger(shiftTrig)
            endif
            set shiftTrig = CreateTrigger()
            call TriggerRegisterTimerEvent(shiftTrig, interval, true)
            call TriggerAddCondition(shiftTrig, Condition(function OnShiftStrengthTick))
            call SaveUnitHandle(HY, GetHandleId(shiftTrig), HY_KEY_OWNER, owner)
            call SaveReal(HY, GetHandleId(shiftTrig), HY_KEY_MANA_COST, 30. * interval)
            call SaveTriggerHandle(HY, h, HY_KEY_SHIFT_TRIG, shiftTrig)
            call SaveInteger(HY, h, HY_KEY_LAST_ORDER, GetIssuedOrderId())
            call UnitAddAbility(owner, 'A22T')
            call UnitRemoveAbility(owner, 'A22L')
        elseif GetIssuedOrderId() == 852550 then
            if shiftTrig != null then
                call FlushChildHashtable(HY, GetHandleId(shiftTrig))
                call DestroyTrigger(shiftTrig)
            endif
            call SaveTriggerHandle(HY, h, HY_KEY_SHIFT_TRIG, null)
            call SaveInteger(HY, h, HY_KEY_LAST_ORDER, GetIssuedOrderId())
            call UnitRemoveAbility(owner, 'A22L')
            call UnitRemoveAbility(owner, 'A22T')
        elseif GetIssuedOrderId() == 852547 then
            if shiftTrig != null then
                call FlushChildHashtable(HY, GetHandleId(shiftTrig))
                call DestroyTrigger(shiftTrig)
            endif
            call SaveTriggerHandle(HY, h, HY_KEY_SHIFT_TRIG, null)
            call SaveInteger(HY, h, HY_KEY_LAST_ORDER, GetIssuedOrderId())
            call UnitRemoveAbility(owner, 'A22L')
            call UnitRemoveAbility(owner, 'A22T')
        elseif GetIssuedOrderId() == 852548 then
            if IssueImmediateOrderById(owner, 852549) == false then
                call IssueImmediateOrderById(owner, 852550)
            endif
        elseif GetIssuedOrderId() == 852545 then
            if IssueImmediateOrderById(owner, 852546) == false then
                call IssueImmediateOrderById(owner, 852547)
            endif
        endif
        set trig = null
        set owner = null
        set shiftTrig = null
        return false
    endfunction

    // 敏捷转换
    function MorphOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger trig
        local integer h
        local integer level = GetUnitAbilityLevel(owner, ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID)
        if level == 1 then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call UnitAddPermanentAbility(owner, ATTRIBUTESHIFT_STRENGTH_GAIN_ABILITY_ID)
            call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_ISSUED_ORDER)
            call TriggerAddCondition(trig, Condition(function OnOrderIssued))
            call SaveTriggerHandle(HY, h, HY_KEY_SHIFT_TRIG, null)
            set trig = null
        else
            call SetUnitAbilityLevel(owner, ATTRIBUTESHIFT_STRENGTH_GAIN_ABILITY_ID, level)
        endif
        set owner = null
        set trig = null
    endfunction

endscope
