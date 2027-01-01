scope Overcharge

    //***************************************************************************
    //*
    //*  过载
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_OVERCHARGE = GetHeroSKillIndexBySlot(HERO_INDEX_GUARDIAN_WISP, 3)

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_TETHERED = 17
    endglobals

    private function RemoveBuff takes unit target returns nothing
        call UnitRemoveAbility(target, 'A1VM')
        if LoadBoolean(ExtraHT, GetHandleId(target), HTKEY_DAMAGE_OVERCHARGE) then
            call SaveBoolean(ExtraHT, GetHandleId(target), HTKEY_DAMAGE_OVERCHARGE, false)
        endif
    endfunction

    private function OnUnitDeath takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_OWNER)

        call RemoveBuff(target)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig = null
        set target = null
        return false
    endfunction

    private function ApplyBuff takes unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call SaveUnitHandle(HY, h, HY_KEY_OWNER, target)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnUnitDeath))
        call UnitAddPermanentAbilitySetLevel(target, 'A1VM', level)
        if not LoadBoolean(ExtraHT, GetHandleId(target), HTKEY_DAMAGE_OVERCHARGE) then
            call SaveBoolean(ExtraHT, GetHandleId(target), HTKEY_DAMAGE_OVERCHARGE, true)
        endif
        set trig = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = GetUnitAbilityLevel(owner, 'A28Q')
        local unit prevTethered = LoadUnitHandle(HY, h, HY_KEY_TETHERED)
        // 共享闪电之链连线目标 652
        local unit curTethered = LoadUnitHandle(HY, GetHandleId(owner), 652)
        local boolean isActive = false
        local real hpCost = .2 * (GetWidgetLife(owner) * .025)
        local real manaCost = .2 * (GetUnitState(owner, UNIT_STATE_MANA) * .025)

        if GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER then
            if GetIssuedOrderId() == 852589 then
                call ApplyBuff(owner, level)
            elseif GetIssuedOrderId() == 852590 then
                call RemoveBuff(owner)
            endif
        endif

        if GetUnitAbilityLevel(owner, 'A1VM') > 0 then
            set isActive = true
            call SetWidgetLife(owner, RMaxBJ(GetWidgetLife(owner) - hpCost, 1))
            call SetUnitState(owner, UNIT_STATE_MANA, RMaxBJ(GetUnitState(owner, UNIT_STATE_MANA) - manaCost, 1))
        endif

        if curTethered == null then
            if prevTethered != null then
                call RemoveBuff(prevTethered)
                set prevTethered = null
                call SaveUnitHandle(HY, h, HY_KEY_TETHERED, prevTethered)
            endif
        else
            if prevTethered == null then
                set prevTethered = curTethered
                if isActive then
                    call SaveUnitHandle(HY, h, HY_KEY_TETHERED, prevTethered)
                    call ApplyBuff(prevTethered, level)
                else
                    call RemoveBuff(prevTethered)
                endif
            elseif prevTethered != curTethered then
                call RemoveBuff(prevTethered)
                if isActive then
                    set prevTethered = curTethered
                    call SaveUnitHandle(HY, h, HY_KEY_TETHERED, prevTethered)
                    call ApplyBuff(prevTethered, level)
                endif
            elseif isActive == false then
                call RemoveBuff(prevTethered)
            elseif prevTethered == curTethered then
                if isActive then
                    set prevTethered = curTethered
                    call SaveUnitHandle(HY, h, HY_KEY_TETHERED, prevTethered)
                    call ApplyBuff(prevTethered, level)
                endif
            endif
        endif

        set trig = null
        set owner = null
        set prevTethered = null
        set curTethered = null
        return false
    endfunction

    function OverchargeOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveUnitHandle(HY, h, HY_KEY_TETHERED, null)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(trig, Condition(function OnUpdate))

        set owner = null
        set trig = null
    endfunction

endscope
