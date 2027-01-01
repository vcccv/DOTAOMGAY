scope DrunkenBrawler

    globals
        private constant integer HY_KEY_OWNER = 0
        private constant integer HT_KEY_LAST_EVADE_TIME = 'LSTE'
        private constant integer HT_KEY_LAST_CRIT_TIME = 'LSTC'
    endglobals

    private function OnEvadeResetExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local unit owner = LoadUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER)
        call UnitRemoveAbility(owner, 'A34E')
        call DestroyTimerAndFlushHT_HY(t)
        set t = null
        set owner = null
    endfunction

    private function ScheduleEvadeReset takes unit owner returns nothing
        local timer t = CreateTimer()
        call TimerStart(t, .3, false, function OnEvadeResetExpire)
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        set t = null
    endfunction

    private function OnCritResetExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local unit owner = LoadUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER)
        call UnitRemoveAbility(owner, 'A34F')
        call UnitRemoveAbility(owner, 'A40A')
        call DestroyTimerAndFlushHT_HY(t)
        set t = null
        set owner = null
    endfunction

    private function ScheduleCritReset takes unit owner returns nothing
        local timer t = CreateTimer()
        if X4X(owner) then
            call TimerStart(t, .2, false, function OnCritResetExpire)
        else
            call TimerStart(t, .3, false, function OnCritResetExpire)
        endif
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        set t = null
    endfunction

    private function OnAttackedOrOrb takes nothing returns boolean
        local unit victim = GetTriggerUnit()
        if GetTriggerEventId() == EVENT_UNIT_ATTACKED then
            call SaveReal(ObjectHashTable, GetHandleId(victim), HT_KEY_LAST_EVADE_TIME, GetGameTime())
            call ScheduleEvadeReset(victim)
        else
            if IsAutocastOrb(GetSpellAbilityId()) and GetSpellTargetUnit() == LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_OWNER) then
                call SaveReal(ObjectHashTable, GetHandleId(GetSpellTargetUnit()), HT_KEY_LAST_EVADE_TIME, GetGameTime())
                call ScheduleEvadeReset(GetSpellTargetUnit())
            endif
        endif
        set victim = null
        return false
    endfunction

    private function OnAttack takes nothing returns boolean
        if GetAttacker() == LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_OWNER) and IsUnitEnemy(GetAttacker(), GetOwningPlayer(GetTriggerUnit())) then
            call SaveReal(ObjectHashTable, GetHandleId(GetAttacker()), HT_KEY_LAST_CRIT_TIME, GetGameTime())
            call ScheduleCritReset(GetAttacker())
        endif
        return false
    endfunction

    private function OnGuaranteedTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local unit owner = LoadUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER)
        local integer hu = GetHandleId(owner)
        local real currentTime = GetGameTime()
        if currentTime - LoadReal(ObjectHashTable, hu, HT_KEY_LAST_CRIT_TIME) >= 10 and GetUnitAbilityLevel(owner, 'A34F') == 0 then
            call UnitAddPermanentAbility(owner, 'A34F')
            call UnitAddPermanentAbility(owner, 'A40A')
        endif
        if currentTime - LoadReal(ObjectHashTable, hu, HT_KEY_LAST_EVADE_TIME) >= 10 and GetUnitAbilityLevel(owner, 'A34E') == 0 then
            call UnitAddPermanentAbility(owner, 'A34E')
        endif
        set t = null
        set owner = null
    endfunction

    function DrunkenBrawlerOnLearn takes nothing returns nothing
        local trigger t = CreateTrigger()
        local unit owner = GetTriggerUnit()
        local timer checkTimer = CreateTimer()
        call EnableAttackEffectByTime(1, 0)
        // 被攻击和 主动法球 - 闪避
        call TriggerRegisterUnitEvent(t, owner, EVENT_UNIT_ATTACKED)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function OnAttackedOrOrb))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        // 攻击 - 暴击
        set t = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerAddCondition(t, Condition(function OnAttack))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        call TimerStart(checkTimer, 1, true, function OnGuaranteedTick)
        call SaveUnitHandle(HY, GetHandleId(checkTimer), HY_KEY_OWNER, owner)
        call SaveReal(ObjectHashTable, GetHandleId(owner), HT_KEY_LAST_CRIT_TIME, GetGameTime())
        call SaveReal(ObjectHashTable, GetHandleId(owner), HT_KEY_LAST_EVADE_TIME, GetGameTime())
        set checkTimer = null
        set owner = null
        set t = null
    endfunction

endscope
