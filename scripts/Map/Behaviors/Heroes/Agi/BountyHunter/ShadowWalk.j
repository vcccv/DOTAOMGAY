scope ShadowWalk

    globals
        private constant integer SHADOW_WALK_ABILITY_ID = 'A07A'
        private constant integer SHADOW_WALK_ALT_ABILITY_ID = 'QB09'
        private constant integer JINADA_DISPLAY_ABILITY_ID = 'A1IQ'
        private constant integer JINADA_LEVEL_ABILITY_ID = 'A524'
        private constant integer HY_KEY_JINADA_READY = 'A1IQ' + 183

        private constant integer HY_KEY_INIT_TICK = 0
        private constant integer HY_KEY_ATTACKER = 2
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_BONUS_DAMAGE_LOCK = 2487
        private constant integer HY_KEY_FADE_LOCK = 2488
    endglobals

    private function OnBackstabDamage takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local integer level = GetUnitAbilityLevel(attacker, SHADOW_WALK_ABILITY_ID)

        if level < 1 then
            set level = GetUnitAbilityLevel(attacker, SHADOW_WALK_ALT_ABILITY_ID)
        endif
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == attacker then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                if (LoadInteger(HY, GetHandleId(attacker), HY_KEY_BONUS_DAMAGE_LOCK) == 1) == false then
                    call StartTimedUnitFlag(attacker, HY_KEY_BONUS_DAMAGE_LOCK, .5)
                    if IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and IsUnitEnemy(target, GetOwningPlayer(attacker)) then
                        call UnitDamageTargetEx(attacker, target, 2, 30 * level)
                        call CommonTextTag(I2S(R2I(30 * level)), 1, attacker, .027, 216, 0, 0, 216)
                    endif
                endif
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

    private function RegisterBackstabDamage takes nothing returns nothing
        local trigger t = CreateTrigger()
        local unit target = GetTriggerUnit()
        local unit attacker = GetAttacker()
        local integer h = GetHandleId(t)

        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(t, 2, false)
        call TriggerAddCondition(t, Condition(function OnBackstabDamage))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)

        set target = null
        set attacker = null
        set t = null
    endfunction

    private function OnShadowWalkEvent takes nothing returns boolean
        local integer level
        local unit caster

        if GetTriggerEventId() == EVENT_UNIT_SPELL_CAST or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            set caster = LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CASTER)
            set level = GetUnitAbilityLevel(GetAttacker(), JINADA_LEVEL_ABILITY_ID)
            if LoadBoolean(HY, GetHandleId(caster), HY_KEY_JINADA_READY) then
                set level = GetUnitAbilityLevel(caster, JINADA_DISPLAY_ABILITY_ID)
                if level == 0 then
                    call UnitRemoveAbility(caster, 'A1J4')
                    call UnitRemoveAbility(caster, 'A1J3')
                    call UnitRemoveAbility(caster, 'A1J5')
                    call UnitRemoveAbility(caster, 'A1IU')
                elseif level == 1 then
                    call UnitRemoveAbility(caster, 'A1J3')
                    call UnitRemoveAbility(caster, 'A1J5')
                    call UnitRemoveAbility(caster, 'A1IU')
                elseif level == 2 then
                    call UnitRemoveAbility(caster, 'A1J4')
                    call UnitRemoveAbility(caster, 'A1J5')
                    call UnitRemoveAbility(caster, 'A1IU')
                elseif level == 3 then
                    call UnitRemoveAbility(caster, 'A1J4')
                    call UnitRemoveAbility(caster, 'A1J3')
                    call UnitRemoveAbility(caster, 'A1IU')
                elseif level == 4 then
                    call UnitRemoveAbility(caster, 'A1J4')
                    call UnitRemoveAbility(caster, 'A1J3')
                    call UnitRemoveAbility(caster, 'A1J5')
                endif
            else
                call UnitRemoveAbility(caster, 'A1J4')
                call UnitRemoveAbility(caster, 'A1J3')
                call UnitRemoveAbility(caster, 'A1J5')
                call UnitRemoveAbility(caster, 'A1IU')
            endif
            call FlushChildHashtable(HY, GetHandleId(GetTriggeringTrigger()))
            call DestroyTrigger(GetTriggeringTrigger())
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
            if GetAttacker() == LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CASTER) then
                if (LoadInteger(HY, GetHandleId(GetAttacker()), HY_KEY_FADE_LOCK) == 1) == false then
                    call FlushChildHashtable(HY, GetHandleId(GetTriggeringTrigger()))
                    call DestroyTrigger(GetTriggeringTrigger())
                    call RegisterBackstabDamage()
                endif
                if LoadBoolean(HY, GetHandleId(GetAttacker()), HY_KEY_JINADA_READY) then
                    set level = GetUnitAbilityLevel(GetAttacker(), JINADA_LEVEL_ABILITY_ID)
                    if level == 0 then
                        call UnitRemoveAbility(GetAttacker(), 'A1J4')
                        call UnitRemoveAbility(GetAttacker(), 'A1J3')
                        call UnitRemoveAbility(GetAttacker(), 'A1J5')
                        call UnitRemoveAbility(GetAttacker(), 'A1IU')
                    elseif level == 1 then
                        call UnitRemoveAbility(GetAttacker(), 'A1J3')
                        call UnitRemoveAbility(GetAttacker(), 'A1J5')
                        call UnitRemoveAbility(GetAttacker(), 'A1IU')
                    elseif level == 2 then
                        call UnitRemoveAbility(GetAttacker(), 'A1J4')
                        call UnitRemoveAbility(GetAttacker(), 'A1J5')
                        call UnitRemoveAbility(GetAttacker(), 'A1IU')
                    elseif level == 3 then
                        call UnitRemoveAbility(GetAttacker(), 'A1J4')
                        call UnitRemoveAbility(GetAttacker(), 'A1J3')
                        call UnitRemoveAbility(GetAttacker(), 'A1IU')
                    elseif level == 4 then
                        call UnitRemoveAbility(GetAttacker(), 'A1J4')
                        call UnitRemoveAbility(GetAttacker(), 'A1J3')
                        call UnitRemoveAbility(GetAttacker(), 'A1J5')
                    endif
                else
                    call UnitRemoveAbility(GetAttacker(), 'A1J4')
                    call UnitRemoveAbility(GetAttacker(), 'A1J3')
                    call UnitRemoveAbility(GetAttacker(), 'A1J5')
                    call UnitRemoveAbility(GetAttacker(), 'A1IU')
                endif
            endif
        else
            if LoadBoolean(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_INIT_TICK) then
                set caster = LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CASTER)
                call L6X(caster)
                call UZV(caster, 'I0TG')
                call RemoveSavedBoolean(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_INIT_TICK)
            else
                set caster = LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CASTER)
                if LoadBoolean(HY, GetHandleId(caster), HY_KEY_JINADA_READY) == false then
                    call UnitRemoveAbility(caster, 'A1J4')
                    call UnitRemoveAbility(caster, 'A1J3')
                    call UnitRemoveAbility(caster, 'A1J5')
                    call UnitRemoveAbility(caster, 'A1IU')
                endif
                call FlushChildHashtable(HY, GetHandleId(GetTriggeringTrigger()))
                call DestroyTrigger(GetTriggeringTrigger())
            endif
        endif

        set caster = null
        return false
    endfunction

    function ShadowWalkOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())

        call StartTimedUnitFlag(caster, HY_KEY_FADE_LOCK, 1.25 - 0.25 * level - 0.01)
        call TriggerRegisterTimerEvent(t, 10 + 5 * level, false)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_CAST)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterTimerEvent(t, 0, false)
        call SaveBoolean(HY, h, HY_KEY_INIT_TICK, true)
        call TriggerAddCondition(t, Condition(function OnShadowWalkEvent))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call UnitAddPermanentAbility(caster, 'A1J4')
        call UnitAddPermanentAbility(caster, 'A1J3')
        call UnitAddPermanentAbility(caster, 'A1J5')
        call UnitAddPermanentAbility(caster, 'A1IU')
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A1J4', false)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A1J3', false)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A1J5', false)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A1IU', false)

        set t = null
        set target = null
        set caster = null
    endfunction

endscope
