scope CorrosiveSkin

    globals
        private constant integer CORROSIVE_SKIN_ABILITY_ID = 'A0MM'
        private constant integer SLOW_L1_ABILITY_ID = 'A23S'
        private constant integer SLOW_L2_ABILITY_ID = 'A23P'
        private constant integer SLOW_L3_ABILITY_ID = 'A23Q'
        private constant integer SLOW_L4_ABILITY_ID = 'A23R'
        private constant integer CORROSIVE_SKIN_BUFF_ID = 'B0EA'

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_ATTACKER = 17
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_EXPIRE_TIME = 684

        private boolean isDealingDamage = false
    endglobals

    private function OnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real expireTime = LoadReal(HY, GetHandleId(attacker), HY_KEY_EXPIRE_TIME)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or expireTime < GetGameTime() or IsUnitMagicImmune(attacker) then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call SaveReal(HY, GetHandleId(attacker), HY_KEY_EXPIRE_TIME, .0)
            call UnitRemoveAbility(attacker, SLOW_L1_ABILITY_ID)
            call UnitRemoveAbility(attacker, SLOW_L2_ABILITY_ID)
            call UnitRemoveAbility(attacker, SLOW_L3_ABILITY_ID)
            call UnitRemoveAbility(attacker, SLOW_L4_ABILITY_ID)
            call UnitRemoveAbility(attacker, CORROSIVE_SKIN_BUFF_ID)
        else
            set isDealingDamage = true
            call UnitDamageTargetEx(owner, attacker, 1, 5 + 5 * level)
            set isDealingDamage = false
        endif

        set t = null
        set owner = null
        set attacker = null
        return false
    endfunction

    private function ApplyCorrosiveSkin takes nothing returns nothing
        local trigger t
        local integer h
        local unit owner = GetTriggerUnit()
        local unit attacker = GetEventDamageSource()
        local real expireTime = LoadReal(HY, GetHandleId(attacker), HY_KEY_EXPIRE_TIME)
        local integer level = GetUnitAbilityLevel(owner, CORROSIVE_SKIN_ABILITY_ID)

        if expireTime <= GetGameTime() then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 1, true)
            call TriggerRegisterDeathEvent(t, attacker)
            call TriggerAddCondition(t, Condition(function OnTick))
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            if DVX(attacker) == false then
                if level == 1 then
                    call UnitAddPermanentAbility(attacker, SLOW_L1_ABILITY_ID)
                elseif level == 2 then
                    call UnitAddPermanentAbility(attacker, SLOW_L2_ABILITY_ID)
                elseif level == 3 then
                    call UnitAddPermanentAbility(attacker, SLOW_L3_ABILITY_ID)
                elseif level == 4 then
                    call UnitAddPermanentAbility(attacker, SLOW_L4_ABILITY_ID)
                endif
            endif
        endif
        call SaveReal(HY, GetHandleId(attacker), HY_KEY_EXPIRE_TIME, GetGameTime() + 4)

        set t = null
        set owner = null
        set attacker = null
    endfunction

    private function OnDamaged takes nothing returns boolean
        if GetUnitAbilityLevel(GetTriggerUnit(), CORROSIVE_SKIN_ABILITY_ID) > 0 and IsAliveNotStrucNotWard(GetEventDamageSource()) and IsUnitEnemy(GetEventDamageSource(), GetOwningPlayer(GetTriggerUnit())) and IsUnitMagicImmune(GetEventDamageSource()) == false and GetUnitDistanceEx(GetEventDamageSource(), GetTriggerUnit()) <= 1400 then
            if not IsUnitBroken(GetTriggerUnit()) and isDealingDamage == false then
                call ApplyCorrosiveSkin()
            endif
        endif
        return false
    endfunction

    function CorrosiveSkinOnLearn takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterUnitEvent(t, GetTriggerUnit(), EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnDamaged))
        set t = null
    endfunction

endscope
