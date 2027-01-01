scope StasisTrap

    //***************************************************************************
    //*
    //*  麻痹陷阱
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_TRAP_UNIT = 0
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    private function StasisTrapOnWatchEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = null
        local unit trap = LoadUnitHandle(HY, h, HY_KEY_TRAP_UNIT)
        local group g = null
        local unit dummy = null

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if GetKillingUnit() != null then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                call TriggerRegisterTimerEvent(t, 0, false)
            endif
        elseif GetTriggerEvalCount(t) == 1 then
            call TriggerRegisterUnitInRange(t, trap, 450, null)
        elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            call DisableTrigger(t)
            call KillUnit(trap)
            call SetUnitAnimationByIndex(trap, 3)
            set g = AllocationGroup(279)
            set TempUnit = trap
            call GroupEnumUnitsInArea(g, GetUnitX(trap), GetUnitY(trap), 450, Condition(function FilterLivingEnemyNonStructureNonWard))
            loop
                set target = FirstOfGroup(g)
                exitwhen target == null
                set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
                call UnitAddAbility(dummy, 'A38L')
                call SetUnitAbilityLevel(dummy, 'A38L', LoadInteger(HY, h, HY_KEY_LEVEL))
                call IssueTargetOrderById(dummy, 852095, target)
                call GroupRemoveUnit(g, target)
            endloop
            set dummy = null
            call DeallocateGroup(g)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set target = GetTriggerUnit()
            if IsUnitEnemy(target, GetOwningPlayer(trap)) and IsUnitMagicImmune(target) == false and not IsUnitWard(target) then
                if IsUnitAlly(trap, LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
                    call SetUnitAnimationByIndex(trap, 5)
                endif
                call TriggerRegisterTimerEvent(t, 1.5, false)
            endif
        endif

        set t = null
        set trap = null
        set target = null
        set g = null
        set dummy = null
        return false
    endfunction

    private function StasisTrapOnEnterWorld takes nothing returns boolean
        local unit trap
        local trigger t
        local integer h

        if GetUnitTypeId(GetTriggerUnit()) == 'otot' then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            set trap = GetTriggerUnit()
            call SaveUnitHandle(HY, h, HY_KEY_TRAP_UNIT, trap)
            call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(trap))], 'A06H'))
            call TriggerRegisterTimerEvent(t, 1.5, false)
            call TriggerRegisterDeathEvent(t, trap)
            call TriggerAddCondition(t, Condition(function StasisTrapOnWatchEvent))
            set t = null
            set trap = null
        endif

        return false
    endfunction

    function StasisTrapOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()

        call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
        call TriggerAddCondition(t, Condition(function StasisTrapOnEnterWorld))

        set t = null
    endfunction

endscope
