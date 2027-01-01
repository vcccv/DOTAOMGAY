scope Rot

    //***************************************************************************
    //*
    //*  腐烂
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ROT = GetHeroSKillIndexBySlot(HERO_INDEX_PUDGE, 2)

        private constant integer HY_KEY_OWNER = 0
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer ownerH = GetHandleId(owner)
        local group g
        local unit first
        local real damage

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DestroyTrigger(trig)
            call FlushChildHashtable(HY, h)
            call RemoveSavedHandle(HY, ownerH, 'A0AZ')
        elseif IsUnitHidden(owner) == false then
            set g = AllocationGroup(379)
            set TempUnit = owner
            call GroupEnumUnitsInArea(g, GetUnitX(owner), GetUnitY(owner), 275, Condition(function FilterLivingEnemyNonStructureNonWard))
            set damage = 7 * GetUnitAbilityLevel(owner, 'A06K')
            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call UnitDamageTargetEx(owner, first, 1, damage)
                call GroupRemoveUnit(g, first)
            endloop
            call UnitDamageTargetEx(owner, owner, 1, damage)
            call DeallocateGroup(g)
            set g = null
        endif

        set trig = null
        set owner = null
        return false
    endfunction

    private function SetActive takes boolean enabled returns nothing
        local trigger trig = null
        local integer h = 0
        local unit owner = GetTriggerUnit()
        local integer ownerH = GetHandleId(owner)

        if HaveSavedHandle(HY, ownerH, 'A0AZ') then
            set trig = LoadTriggerHandle(HY, ownerH, 'A0AZ')
            set h = GetHandleId(trig)
        elseif enabled then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveTriggerHandle(HY, ownerH, 'A0AZ', trig)
            call TriggerRegisterDeathEvent(trig, owner)
            call TriggerRegisterTimerEvent(trig, .2, true)
            call TriggerRegisterTimerEvent(trig, .0, false)
            call TriggerAddCondition(trig, Condition(function OnTick))
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        endif

        if enabled == false then
            if trig != null then
                call DestroyTrigger(trig)
                call FlushChildHashtable(HY, h)
                call RemoveSavedHandle(HY, ownerH, 'A0AZ')
            endif
        endif

        set trig = null
        set owner = null
    endfunction

    private function HasRotAbility takes nothing returns boolean
        return GetUnitAbilityLevel(GetTriggerUnit(), 'A06K') > 0
    endfunction

    private function OnIssuedOrder takes nothing returns nothing
        if GetIssuedOrderId() == 852177 then
            call UnitAddPermanentAbility(GetTriggerUnit(), 'A0AZ')
            call SetActive(true)
        elseif GetIssuedOrderId() == 852178 then
            call UnitRemoveAbility(GetTriggerUnit(), 'A0AZ')
            call SetActive(false)
        endif
    endfunction

    function RotOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()

        call TriggerRegisterUserUnitEvent(trig, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(trig, Condition(function HasRotAbility))
        call TriggerAddAction(trig, function OnIssuedOrder)

        set trig = null
    endfunction

endscope
