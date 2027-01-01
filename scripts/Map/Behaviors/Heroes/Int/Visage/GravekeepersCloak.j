scope GravekeepersCloak

    //***************************************************************************
    //*
    //*  陵卫斗篷
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_LAYERS = 425
        private constant integer HY_KEY_MAIN_TRIGGER_HANDLE = 426
    endglobals

    private function SyncGravekeepersCloakAbility takes unit owner, integer level, integer layers returns nothing
        call UnitRemoveAbility(owner, 'A1KR')
        call UnitRemoveAbility(owner, 'A1KS')
        call UnitRemoveAbility(owner, 'A1KQ')
        call UnitRemoveAbility(owner, 'A1KP')
        call UnitRemoveAbility(owner, 'A1K1')
        call UnitRemoveAbility(owner, 'A1KW')
        call UnitRemoveAbility(owner, 'A1KX')
        call UnitRemoveAbility(owner, 'A1KY')
        call UnitRemoveAbility(owner, 'A1L4')
        call UnitRemoveAbility(owner, 'A1L3')
        call UnitRemoveAbility(owner, 'A1L2')
        call UnitRemoveAbility(owner, 'A1L1')
        call UnitRemoveAbility(owner, 'A1L8')
        call UnitRemoveAbility(owner, 'A1L7')
        call UnitRemoveAbility(owner, 'A1L9')
        call UnitRemoveAbility(owner, 'A1LB')

        if level == 1 then
            if layers == 1 then
                call UnitAddPermanentAbility(owner, 'A1KR')
            elseif layers == 2 then
                call UnitAddPermanentAbility(owner, 'A1KS')
            elseif layers == 3 then
                call UnitAddPermanentAbility(owner, 'A1KQ')
            elseif layers == 4 then
                call UnitAddPermanentAbility(owner, 'A1KP')
            endif
        elseif level == 2 then
            if layers == 1 then
                call UnitAddPermanentAbility(owner, 'A1K1')
            elseif layers == 2 then
                call UnitAddPermanentAbility(owner, 'A1KW')
            elseif layers == 3 then
                call UnitAddPermanentAbility(owner, 'A1KX')
            elseif layers == 4 then
                call UnitAddPermanentAbility(owner, 'A1KY')
            endif
        elseif level == 3 then
            if layers == 1 then
                call UnitAddPermanentAbility(owner, 'A1L4')
            elseif layers == 2 then
                call UnitAddPermanentAbility(owner, 'A1L3')
            elseif layers == 3 then
                call UnitAddPermanentAbility(owner, 'A1L2')
            elseif layers == 4 then
                call UnitAddPermanentAbility(owner, 'A1L1')
            endif
        elseif level == 4 then
            if layers == 1 then
                call UnitAddPermanentAbility(owner, 'A1L8')
            elseif layers == 2 then
                call UnitAddPermanentAbility(owner, 'A1L7')
            elseif layers == 3 then
                call UnitAddPermanentAbility(owner, 'A1L9')
            elseif layers == 4 then
                call UnitAddPermanentAbility(owner, 'A1LB')
            endif
        endif
    endfunction

    private function GravekeepersCloakOnLayerRegen takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer mainHandle = LoadInteger(HY, h, HY_KEY_MAIN_TRIGGER_HANDLE)
        local unit owner = LoadUnitHandle(HY, mainHandle, HY_KEY_OWNER)
        local integer layers = IMinBJ(LoadInteger(HY, mainHandle, HY_KEY_LAYERS) + 1, 4)
        local integer level = GetUnitAbilityLevel(owner, 'A0VX')

        call SaveInteger(HY, mainHandle, HY_KEY_LAYERS, layers)
        call SyncGravekeepersCloakAbility(owner, level, layers)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set owner = null
        return false
    endfunction

    private function GravekeepersCloakOnResync takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer mainHandle = LoadInteger(HY, h, HY_KEY_MAIN_TRIGGER_HANDLE)
        local unit owner = LoadUnitHandle(HY, mainHandle, HY_KEY_OWNER)
        local integer layers = LoadInteger(HY, mainHandle, HY_KEY_LAYERS)
        local integer level = GetUnitAbilityLevel(owner, 'A0VX')

        call SyncGravekeepersCloakAbility(owner, level, layers)
        call DestroyTrigger(t)
        call FlushChildHashtable(HY, h)

        set owner = null
        set t = null
        return false
    endfunction

    private function GravekeepersCloakOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer layers = LoadInteger(HY, h, HY_KEY_LAYERS)
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), 'A0VX')
        local trigger childTrig

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamage() > 2 and GetEventDamageSource() != GetTriggerUnit() and IsPlayerValid(GetOwningPlayer(GetEventDamageSource())) and FK then
                set layers = IMaxBJ(layers - 1, 0)
                if IsUnitBroken(owner) then
                    set layers = 0
                endif
                call SaveInteger(HY, h, HY_KEY_LAYERS, layers)
                call SyncGravekeepersCloakAbility(owner, level, layers)
                set childTrig = CreateTrigger()
                call TriggerRegisterTimerEvent(childTrig, 4, false)
                call TriggerAddCondition(childTrig, Condition(function GravekeepersCloakOnLayerRegen))
                call SaveInteger(HY, GetHandleId(childTrig), HY_KEY_MAIN_TRIGGER_HANDLE, h)
                set childTrig = null
            endif
        else
            set childTrig = CreateTrigger()
            call TriggerRegisterTimerEvent(childTrig, 0.4, false)
            call TriggerAddCondition(childTrig, Condition(function GravekeepersCloakOnResync))
            call SaveInteger(HY, GetHandleId(childTrig), HY_KEY_MAIN_TRIGGER_HANDLE, h)
            set childTrig = null
        endif

        set t = null
        set owner = null
        return false
    endfunction

    function GravekeepersCloakOnLearn takes nothing returns nothing
        local trigger t = null
        local integer h
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A0VX')

        if level == 1 then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterUnitEvent(t, owner, EVENT_UNIT_DAMAGED)
            call TriggerRegisterUnitEvent(t, owner, EVENT_UNIT_SPELL_EFFECT)
            call TriggerAddCondition(t, Condition(function GravekeepersCloakOnEvent))
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call SaveInteger(HY, h, HY_KEY_LAYERS, 4)
        endif
        call SyncGravekeepersCloakAbility(owner, level, 4)

        set t = null
        set owner = null
    endfunction

    function GravekeepersCloakOnHeroInit takes nothing returns nothing
        call SetAllPlayerAbilityUnavailable('A1KR')
        call SetAllPlayerAbilityUnavailable('A1KS')
        call SetAllPlayerAbilityUnavailable('A1KQ')
        call SetAllPlayerAbilityUnavailable('A1KP')
        call SetAllPlayerAbilityUnavailable('A1K1')
        call SetAllPlayerAbilityUnavailable('A1KW')
        call SetAllPlayerAbilityUnavailable('A1KX')
        call SetAllPlayerAbilityUnavailable('A1KY')
        call SetAllPlayerAbilityUnavailable('A1L4')
        call SetAllPlayerAbilityUnavailable('A1L3')
        call SetAllPlayerAbilityUnavailable('A1L2')
        call SetAllPlayerAbilityUnavailable('A1L1')
        call SetAllPlayerAbilityUnavailable('A1L8')
        call SetAllPlayerAbilityUnavailable('A1L7')
        call SetAllPlayerAbilityUnavailable('A1L9')
        call SetAllPlayerAbilityUnavailable('A1LB')
    endfunction

endscope
