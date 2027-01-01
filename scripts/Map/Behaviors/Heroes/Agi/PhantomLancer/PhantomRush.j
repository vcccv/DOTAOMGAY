
scope PhantomRush

    globals
        constant integer SKILL_INDEX_PHANTOM_RUSH = GetHeroSKillIndexBySlot(HERO_INDEX_PHANTOM_LANCER, 3)

        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_OWNER_ID = 0
        private constant integer HY_KEY_MAX_DIST = 0
        private constant integer HY_KEY_MOVING_TO_LAST = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_BOOSTING = 5
        private constant integer HY_KEY_LAST_X = 10
        private constant integer HY_KEY_LAST_Y = 11
    endglobals

    // 幻影冲锋学习/升级
    function PhantomRushOnLearn takes nothing returns boolean
        call UnitAddPermanentAbility(GetTriggerUnit(), 'A46D')
        call SetUnitAbilityLevel(GetTriggerUnit(), 'A46D', GetUnitAbilityLevel(GetTriggerUnit(), 'A46E'))
        call SetHeroAgi(GetTriggerUnit(), GetHeroAgi(GetTriggerUnit(), false) + 5, true)
        return false
    endfunction

    private function StopRush takes unit owner, integer uh, trigger trig returns nothing
        local integer h = GetHandleId(trig)
        call UnitRemoveAbility(owner, 'A46F')
        call UnitRemoveAbility(owner, 'B46F')
        if GetUnitAbilityLevel(owner, 'A46D') > 0 and LoadBoolean(HY, h, HY_KEY_BOOSTING) then
            call SetUnitNoLimitMoveSpeed(owner, 0)
            call UnitDecPhasedMovementCount(owner)
        endif
        if GetHandleId(owner) > 0 then
            call RemoveSavedHandle(HY, GetHandleId(owner), 'A46E')
        else
            call RemoveSavedHandle(HY, LoadInteger(HY, h, HY_KEY_OWNER_ID), 'A46E')
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
    endfunction

    private function OnRushUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer uh = LoadInteger(HY, h, HY_KEY_OWNER_ID)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real distance
        local real maxDist = LoadReal(HY, h, HY_KEY_MAX_DIST)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if GetTriggerUnit() == owner then
                call StopRush(owner, uh, trig)
            else
                if GetUnitCurrentOrder(owner) != ORDER_move then
                    // 目标死亡后继续奔向其最后坐标
                    call DisableTrigger(trig)
                    call IssuePointOrderById(owner, ORDER_move, LoadReal(HY, h, HY_KEY_LAST_X), LoadReal(HY, h, HY_KEY_LAST_Y))
                    call EnableTrigger(trig)
                endif
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_ATTACKED then
            if GetAttacker() == owner then
                call StopRush(owner, uh, trig)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_POINT_ORDER then
            if GetIssuedOrderId() != ORDER_attack and not (GetIssuedOrderId() == ORDER_smart and GetOrderTargetUnit() != null and IsUnitEnemy(GetOrderTargetUnit(), GetOwningPlayer(owner))) then
                call StopRush(owner, uh, trig)
            endif
        else
            if IsUnitStunned(owner) or IsUnitHidden(owner) or IsUnitHexed(owner) or (LoadBoolean(HY, h, HY_KEY_BOOSTING) and GetUnitAbilityLevel(owner, 'A46F') == 0) then
                call StopRush(owner, uh, trig)
            else
                set distance = GetUnitDistanceEx(owner, target)
                if LoadBoolean(HY, h, HY_KEY_BOOSTING) and (distance > (maxDist + 150) or not IsUnitVisibleToPlayer(target, GetOwningPlayer(owner)) or IsUnitInvulnerable(target)) then
                    if GetUnitCurrentOrder(owner) != ORDER_move then
                        if LoadBoolean(HY, h, HY_KEY_MOVING_TO_LAST) then
                            call StopRush(owner, uh, trig)
                        else
                            call DisableTrigger(trig)
                            call SaveBoolean(HY, h, HY_KEY_MOVING_TO_LAST, true)
                            call IssuePointOrderById(owner, ORDER_move, LoadReal(HY, h, HY_KEY_LAST_X), LoadReal(HY, h, HY_KEY_LAST_Y))
                            call EnableTrigger(trig)
                        endif
                    elseif GetDistanceBetween(GetUnitX(owner), GetUnitY(owner), LoadReal(HY, h, HY_KEY_LAST_X), LoadReal(HY, h, HY_KEY_LAST_Y)) <= 120 then
                        call StopRush(owner, uh, trig)
                    endif
                elseif not LoadBoolean(HY, h, HY_KEY_BOOSTING) then
                    if not LoadBoolean(HY, h, HY_KEY_MOVING_TO_LAST) and GetUnitAbilityLevel(owner, 'A46F') == 0 and distance <= maxDist and GetUnitAbilityLevel(owner, 'A46D') > 0 then
                        call UnitAddPermanentAbility(owner, 'A46F')
                        call SetUnitNoLimitMoveSpeed(owner, 800)
                        call StartUnitAbilityCooldown(owner, 'A46D')
                        call UnitIncPhasedMovementCount(owner)
                        call SaveBoolean(HY, h, HY_KEY_BOOSTING, true)
                    endif
                elseif GetDistanceBetween(GetUnitX(owner), GetUnitY(owner), LoadReal(HY, h, HY_KEY_LAST_X), LoadReal(HY, h, HY_KEY_LAST_Y)) <= 100 then
                    call StopRush(owner, uh, trig)
                else
                    call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target))
                    call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target))
                    call SaveBoolean(HY, h, HY_KEY_MOVING_TO_LAST, false)
                endif
            endif
        endif
        set trig = null
        set owner = null
        set target = null
        return false
    endfunction

    private function StartRush takes nothing returns nothing
        local trigger trig
        local integer h
        local unit owner = GetTriggerUnit()
        local integer uh = GetHandleId(owner)
        local integer level = GetUnitAbilityLevel(owner, 'A46D')
        local unit target = GetOrderTargetUnit()
        local real distance = GetUnitDistanceEx(owner, target)
        local real maxDist = 500 + 100 * level
        local unit lastTarget
        if distance > 200. and MHAbility_GetCooldown(owner, 'A46D') == 0. then
            if HaveSavedHandle(HY, uh, 'A46E') then
                set trig = LoadTriggerHandle(HY, uh, 'A46E')
                set h = GetHandleId(trig)
                set lastTarget = LoadUnitHandle(HY, h, HY_KEY_TARGET)
                if lastTarget != target then
                    call StopRush(owner, uh, trig)
                endif
            else
                set trig = CreateTrigger()
                set h = GetHandleId(trig)
                call SaveTriggerHandle(HY, uh, 'A46E', trig)
                call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
                call SaveInteger(HY, h, HY_KEY_OWNER_ID, uh)
                call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
                call TriggerRegisterTimerEvent(trig, .02, true)
                call TriggerRegisterTimerEvent(trig, 0, false)
                call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_ATTACKED)
                call TriggerRegisterDeathEvent(trig, target)
                call TriggerRegisterDeathEvent(trig, owner)
                call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_ISSUED_ORDER)
                call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_ISSUED_POINT_ORDER)
                call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_ISSUED_TARGET_ORDER)
                call TriggerAddCondition(trig, Condition(function OnRushUpdate))
            endif
            call SaveReal(HY, h, HY_KEY_MAX_DIST, maxDist)
            call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target))
            call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target))
        endif
        set owner = null
        set target = null
        set lastTarget = null
        set trig = null
    endfunction

    private function OnTargetOrder takes nothing returns boolean
        local unit owner = GetTriggerUnit()
        local unit target = GetOrderTargetUnit()
        if target != null and IsUnitEnemy(target, GetOwningPlayer(owner)) and (GetIssuedOrderId() == ORDER_attack or GetIssuedOrderId() == ORDER_smart) then
            if GetUnitAbilityLevel(owner, 'A46D') > 0 and not IsUnitBroken(owner) then
                call StartRush()
            endif
        endif
        set owner = null
        set target = null
        return false
    endfunction

    private function OnIllusionSyncPassive takes nothing returns boolean
        local unit owner
        if IsUnitIllusion(GetTriggerUnit()) then
            set owner = PlayerHeroes[GetPlayerId(GetOwningPlayer(GetTriggerUnit()))]
            if GetUnitAbilityLevel(owner, 'A46E') > 0 and GetUnitTypeId(GetTriggerUnit()) == GetUnitTypeId(owner) then
                call UnitAddPermanentAbility(GetTriggerUnit(), 'A46D')
                call SetUnitAbilityLevel(GetTriggerUnit(), 'A46D', GetUnitAbilityLevel(owner, 'A46E'))
            endif
        endif
        set owner = null
        return false
    endfunction

    // 幻影冲锋触发器初始化
    function PhantomRushOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
        call TriggerAddCondition(trig, Condition(function OnTargetOrder))
        set trig = CreateTrigger()
        call YDWETriggerRegisterEnterRectSimpleNull(trig, GetWorldBounds())
        call TriggerAddCondition(trig, Condition(function OnIllusionSyncPassive))
        set trig = null
    endfunction

endscope
