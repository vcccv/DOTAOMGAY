scope NullField

    //***************************************************************************
    //*
    //*  失效立场
    //*
    //***************************************************************************
    globals
        private integer NullFieldLevel

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_AFFECTED_GROUP = 340
    endglobals

    private function RemoveNullFieldBuffEnum takes nothing returns nothing
        local unit ally = GetEnumUnit()

        if DVX(ally) then
            set ally = null
            return
        endif
        if GetUnitAbilityLevel(ally, 'A27N') > 0 then
            call UnitRemoveAbility(ally, 'A27N')
        endif
        if GetUnitAbilityLevel(ally, 'A27O') > 0 then
            call UnitRemoveAbility(ally, 'A27O')
        endif
        if GetUnitAbilityLevel(ally, 'A27M') > 0 then
            call UnitRemoveAbility(ally, 'A27M')
        endif
        if GetUnitAbilityLevel(ally, 'A27P') > 0 then
            call UnitRemoveAbility(ally, 'A27P')
        endif

        set ally = null
    endfunction

    private function ApplyNullFieldBuffEnum takes nothing returns nothing
        local unit ally = GetEnumUnit()

        if DVX(ally) then
            set ally = null
            return
        endif
        if NullFieldLevel == 1 then
            if GetUnitAbilityLevel(ally, 'A27N') == 0 then
                call UnitAddPermanentAbility(ally, 'A27N')
            endif
        elseif NullFieldLevel == 2 then
            if GetUnitAbilityLevel(ally, 'A27O') == 0 then
                call UnitRemoveAbility(ally, 'A27N')
                call UnitAddPermanentAbility(ally, 'A27O')
            endif
        elseif NullFieldLevel == 3 then
            if GetUnitAbilityLevel(ally, 'A27M') == 0 then
                call UnitRemoveAbility(ally, 'A27N')
                call UnitRemoveAbility(ally, 'A27O')
                call UnitAddPermanentAbility(ally, 'A27M')
            endif
        elseif NullFieldLevel == 4 then
            if GetUnitAbilityLevel(ally, 'A27P') == 0 then
                call UnitRemoveAbility(ally, 'A27N')
                call UnitRemoveAbility(ally, 'A27O')
                call UnitRemoveAbility(ally, 'A27M')
                call UnitAddPermanentAbility(ally, 'A27P')
            endif
        endif

        set ally = null
    endfunction

    private function GrantNullFieldXpEnum takes nothing returns nothing
        local integer xp = 2
        if NullFieldLevel == 2 then
            set xp = 4
        elseif NullFieldLevel == 3 then
            set xp = 6
        elseif NullFieldLevel == 4 then
            set xp = 8
        endif
        call AddHeroXPSimple(GetEnumUnit(), xp, true)
    endfunction

    private function NullFieldXpOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real x = GetUnitX(owner)
        local real y = GetUnitY(owner)
        local group g = AllocationGroup(461)

        if owner == null then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call DeallocateGroup(g)
            set t = null
            set g = null
            return false
        endif

        set TempUnit = owner
        set NullFieldLevel = GetUnitAbilityLevel(owner, 'P211')
        if IsUnitDeath(owner) == false then
            call GroupEnumUnitsInArea(g, x, y, 900, Condition(function B7O))
        endif
        if IsUnitDeath(owner) == false and not IsUnitBroken(owner) then
            call ForGroup(g, function GrantNullFieldXpEnum)
        endif
        call DeallocateGroup(g)

        set t = null
        set owner = null
        set g = null
        return false
    endfunction

    private function NullFieldAuraOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local group prevGroup = LoadGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP)
        local real x = GetUnitX(owner)
        local real y = GetUnitY(owner)
        local group curGroup = AllocationGroup(462)

        if owner == null or GetUnitTypeId(owner) == 0 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call ForGroup(prevGroup, function RemoveNullFieldBuffEnum)
            call DeallocateGroup(prevGroup)
            call DeallocateGroup(curGroup)
            set t = null
            set owner = null
            set prevGroup = null
            set curGroup = null
            return false
        endif

        set TempUnit = owner
        set NullFieldLevel = GetUnitAbilityLevel(owner, 'P211')
        if IsUnitDeath(owner) == false then
            call GroupEnumUnitsInArea(curGroup, x, y, 900, Condition(function B7O))
        endif
        call GroupRemoveGroup(curGroup, prevGroup)
        call ForGroup(prevGroup, function RemoveNullFieldBuffEnum)
        if IsUnitDeath(owner) == false and not IsUnitBroken(owner) then
            call ForGroup(curGroup, function ApplyNullFieldBuffEnum)
        endif
        call SaveGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP, curGroup)
        call DeallocateGroup(prevGroup)

        set t = null
        set owner = null
        set prevGroup = null
        set curGroup = null
        return false
    endfunction

    function NullFieldOnLearn takes nothing returns nothing
        local trigger auraTrig = CreateTrigger()
        local integer auraHandle = GetHandleId(auraTrig)
        local unit owner = GetTriggerUnit()
        local trigger xpTrig = CreateTrigger()
        local integer xpHandle = GetHandleId(xpTrig)

        call TriggerRegisterTimerEvent(auraTrig, 0.3, true)
        call TriggerAddCondition(auraTrig, Condition(function NullFieldAuraOnTick))
        call SaveUnitHandle(HY, auraHandle, HY_KEY_OWNER, owner)
        call SaveGroupHandle(HY, auraHandle, HY_KEY_AFFECTED_GROUP, AllocationGroup(463))

        call TriggerRegisterTimerEvent(xpTrig, 2, true)
        call TriggerAddCondition(xpTrig, Condition(function NullFieldXpOnTick))
        call SaveUnitHandle(HY, xpHandle, HY_KEY_OWNER, owner)

        set auraTrig = null
        set owner = null
        set xpTrig = null
    endfunction

endscope
