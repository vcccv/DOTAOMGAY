scope Jinada

    globals
        private constant integer JINADA_DISPLAY_ABILITY_ID = 'A1IQ'
        private constant integer JINADA_LEVEL_ABILITY_ID = 'A524'
        private constant integer JINADA_VISUAL_ABILITY_ID = 'A1IS'

        // Shared HY keys read by ShadowWalk.j
        private constant integer HY_KEY_JINADA_READY = 'A1IQ' + 183
        private constant integer HY_KEY_JINADA_LAST_TIME = 'A1IQ' + 184

        private constant integer HY_KEY_OWNER = 14
        private constant integer HY_KEY_ATTACKER = 2
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_PARENT_TRIG = 35
        private constant integer HY_KEY_POLL_FLAG = 181
        private constant integer HY_KEY_WATCHED_UNIT = 182
    endglobals

    private function ApplyJinadaSlow takes unit attacker, unit target returns nothing
        call UnitAddAbilityToTimed(target, 'A1IX', 1, 3, 'B0CA')
    endfunction

    private function OnAttackDamage takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == attacker and (GetEventDamage() > 40 or IsUnitType(target, UNIT_TYPE_STRUCTURE) or GetUnitTypeId(target) == 'umtw' or GetUnitTypeId(target) == 'ebal') and LoadBoolean(HY, GetHandleId(attacker), HY_KEY_JINADA_READY) then
                call ApplyJinadaSlow(attacker, target)
                call SaveBoolean(HY, GetHandleId(attacker), HY_KEY_JINADA_READY, false)
                call SaveReal(HY, GetHandleId(attacker), HY_KEY_JINADA_LAST_TIME, GetGameTime() * 1.)
                call UnitRemoveAbility(attacker, JINADA_VISUAL_ABILITY_ID)
                call UnitRemoveAbility(attacker, 'A1J4')
                call UnitRemoveAbility(attacker, 'A1J3')
                call UnitRemoveAbility(attacker, 'A1J5')
                call UnitRemoveAbility(attacker, 'A1IU')
                call FlushChildHashtable(HY, GetHandleId(LoadTriggerHandle(HY, h, HY_KEY_PARENT_TRIG)))
                call DestroyTrigger(LoadTriggerHandle(HY, h, HY_KEY_PARENT_TRIG))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set attacker = null
        set target = null
        return false
    endfunction

    private function OnRemoveCritTimer takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, 0)

        call UnitRemoveAbility(owner, 'A1J4')
        call UnitRemoveAbility(owner, 'A1J3')
        call UnitRemoveAbility(owner, 'A1J5')
        call UnitRemoveAbility(owner, 'A1IU')
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set t = null
        set owner = null
    endfunction

    private function ScheduleRemoveCrit takes unit owner returns nothing
        local timer t = CreateTimer()
        call SaveUnitHandle(HY, GetHandleId(t), 0, owner)
        call TimerStart(t, .2, false, function OnRemoveCritTimer)
        set t = null
    endfunction

    private function OnUnitAttacked takes nothing returns boolean
        local trigger t
        local integer h
        local unit target
        local unit attacker
        local integer level

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SaveBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_JINADA_READY, false)
            call SaveReal(HY, GetHandleId(GetTriggerUnit()), HY_KEY_JINADA_LAST_TIME, GetGameTime() * 1.)
            call UnitRemoveAbility(GetTriggerUnit(), JINADA_VISUAL_ABILITY_ID)
            call UnitRemoveAbility(GetTriggerUnit(), 'A1J4')
            call UnitRemoveAbility(GetTriggerUnit(), 'A1J3')
            call UnitRemoveAbility(GetTriggerUnit(), 'A1J5')
            call UnitRemoveAbility(GetTriggerUnit(), 'A1IU')
            call FlushChildHashtable(HY, GetHandleId(GetTriggeringTrigger()))
            call DestroyTrigger(GetTriggeringTrigger())
        elseif GetAttacker() == LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_WATCHED_UNIT) then
            if IsUnitAlly(GetAttacker(), GetOwningPlayer(GetTriggerUnit())) == false and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitBroken(GetAttacker()) then
                set t = CreateTrigger()
                set h = GetHandleId(t)
                set target = GetTriggerUnit()
                set attacker = GetAttacker()
                call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
                call TriggerRegisterTimerEvent(t, 2.5, false)
                call TriggerAddCondition(t, Condition(function OnAttackDamage))
                call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
                call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
                if X4X(attacker) then
                    call ScheduleRemoveCrit(attacker)
                endif
                call SaveTriggerHandle(HY, h, HY_KEY_PARENT_TRIG, GetTriggeringTrigger())
                set level = GetUnitAbilityLevel(attacker, JINADA_LEVEL_ABILITY_ID)
                if level == 0 then
                    call UnitRemoveAbility(attacker, 'A1J4')
                    call UnitRemoveAbility(attacker, 'A1J3')
                    call UnitRemoveAbility(attacker, 'A1J5')
                    call UnitRemoveAbility(attacker, 'A1IU')
                elseif level == 1 then
                    call UnitRemoveAbility(attacker, 'A1J3')
                    call UnitRemoveAbility(attacker, 'A1J5')
                    call UnitRemoveAbility(attacker, 'A1IU')
                elseif level == 2 then
                    call UnitRemoveAbility(attacker, 'A1J4')
                    call UnitRemoveAbility(attacker, 'A1J5')
                    call UnitRemoveAbility(attacker, 'A1IU')
                elseif level == 3 then
                    call UnitRemoveAbility(attacker, 'A1J4')
                    call UnitRemoveAbility(attacker, 'A1J3')
                    call UnitRemoveAbility(attacker, 'A1IU')
                elseif level == 4 then
                    call UnitRemoveAbility(attacker, 'A1J4')
                    call UnitRemoveAbility(attacker, 'A1J3')
                    call UnitRemoveAbility(attacker, 'A1J5')
                endif
                set target = null
                set attacker = null
                set t = null
            endif
        endif
        return false
    endfunction

    private function OnCooldownPoll takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real now = GetGameTime()
        local integer level = GetUnitAbilityLevel(owner, JINADA_LEVEL_ABILITY_ID)
        local real lastProcTime = LoadReal(HY, GetHandleId(owner), HY_KEY_JINADA_LAST_TIME)
        local boolean isReady = LoadBoolean(HY, GetHandleId(owner), HY_KEY_JINADA_READY)

        if GetUnitAbilityLevel(owner, JINADA_DISPLAY_ABILITY_ID) > 0 and GetUnitAbilityLevel(owner, JINADA_DISPLAY_ABILITY_ID) != level then
            call SetUnitAbilityLevel(owner, JINADA_DISPLAY_ABILITY_ID, level)
        endif
        if now - lastProcTime > 14 - level * 2 and isReady == false and IsPlayerSkillPickedByIndex(GetOwningPlayer(owner), 31 * 4 + 2) and IsUnitDeath(owner) == false then
            call SaveBoolean(HY, GetHandleId(owner), HY_KEY_JINADA_READY, true)
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
            call TriggerRegisterDeathEvent(t, owner)
            call TriggerAddCondition(t, Condition(function OnUnitAttacked))
            call SaveUnitHandle(HY, h, HY_KEY_WATCHED_UNIT, owner)
            call UnitAddPermanentAbility(owner, JINADA_VISUAL_ABILITY_ID)
            if GetUnitAbilityLevel(owner, 'B068') == 0 then
                if level == 1 then
                    call UnitAddPermanentAbility(owner, 'A1J4')
                    call UnitMakeAbilityPermanent(owner, true, 'A1J2')
                    if not Mode__RearmCombos and (GetUnitAbilityLevel(owner, 'A0CY') > 0 or (GetUnitAbilityLevel(owner, 'Y315') > 0 and IsUnitType(owner, UNIT_TYPE_MELEE_ATTACKER))) then
                        call SetUnitAbilityLevel(owner, 'A1J2', 2)
                    endif
                elseif level == 2 then
                    call UnitAddPermanentAbility(owner, 'A1J3')
                    call UnitMakeAbilityPermanent(owner, true, 'A1IT')
                    if not Mode__RearmCombos and (GetUnitAbilityLevel(owner, 'A0CY') > 0 or (GetUnitAbilityLevel(owner, 'Y315') > 0 and IsUnitType(owner, UNIT_TYPE_MELEE_ATTACKER))) then
                        call SetUnitAbilityLevel(owner, 'A1IT', 2)
                    endif
                elseif level == 3 then
                    call UnitAddPermanentAbility(owner, 'A1J5')
                    call UnitMakeAbilityPermanent(owner, true, 'A1J1')
                    if not Mode__RearmCombos and (GetUnitAbilityLevel(owner, 'A0CY') > 0 or (GetUnitAbilityLevel(owner, 'Y315') > 0 and IsUnitType(owner, UNIT_TYPE_MELEE_ATTACKER))) then
                        call SetUnitAbilityLevel(owner, 'A1J1', 2)
                    endif
                elseif level == 4 then
                    call UnitAddPermanentAbility(owner, 'A1IU')
                    call UnitMakeAbilityPermanent(owner, true, 'A1J0')
                    if not Mode__RearmCombos and (GetUnitAbilityLevel(owner, 'A0CY') > 0 or (GetUnitAbilityLevel(owner, 'Y315') > 0 and IsUnitType(owner, UNIT_TYPE_MELEE_ATTACKER))) then
                        call SetUnitAbilityLevel(owner, 'A1J0', 2)
                    endif
                endif
            endif
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(owner), 'A1J4', false)
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(owner), 'A1J3', false)
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(owner), 'A1J5', false)
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(owner), 'A1IU', false)
        elseif isReady == false and GetUnitAbilityLevel(owner, 'B068') == 0 then
            call UnitRemoveAbility(owner, JINADA_VISUAL_ABILITY_ID)
            call UnitRemoveAbility(owner, 'A1J4')
            call UnitRemoveAbility(owner, 'A1J3')
            call UnitRemoveAbility(owner, 'A1J5')
            call UnitRemoveAbility(owner, 'A1IU')
        endif

        set t = null
        set owner = null
        return false
    endfunction

    function JinadaOnInit takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call UnitAddPermanentAbility(owner, JINADA_DISPLAY_ABILITY_ID)
        call TriggerRegisterTimerEvent(t, .5, true)
        call TriggerAddCondition(t, Condition(function OnCooldownPoll))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveInteger(HY, h, HY_KEY_POLL_FLAG, 0)

        set owner = null
        set t = null
    endfunction

    function JinadaOnLearn takes nothing returns nothing
        if IsUnitIllusion(GetTriggerUnit()) == false then
            call JinadaOnInit()
        endif
    endfunction

endscope
