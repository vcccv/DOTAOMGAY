scope Meld

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_ATTACK_STARTED = 0
        private constant integer HY_KEY_TIMER_PHASE = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_UNIT = 14
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_MELD_TRIG = 353
    endglobals

    private function OnArmorDebuffExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        call UnitRemoveAbility(LoadUnitHandle(HY, h, HY_KEY_UNIT), 'A0RC')
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        return false
    endfunction

    private function ApplyMeldStrike takes unit caster, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_UNIT, target)
        call TriggerRegisterTimerEvent(trig, 10, false)
        call TriggerAddCondition(trig, Condition(function OnArmorDebuffExpired))
        call UnitAddPermanentAbility(target, 'A0RC')
        call SetUnitAbilityLevel(target, 'A0RC', level)
        call UnitDamageTargetEx(caster, target, 2, 50 * level)
        call CommonTextTag(I2S(50 * level), 1, target, .03, 255, 0, 0, 255)
        call UnitRemoveAbility(caster, 'B08K')
        set trig = null
    endfunction

    private function OnStrikeMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local trigger meldTrig = LoadTriggerHandle(HY, h, HY_KEY_MELD_TRIG)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == caster and SpellDamageCount < 1 and FK then
                call DisableTrigger(trig)
                call FlushChildHashtable(HY, GetHandleId(meldTrig))
                call DestroyTrigger(meldTrig)
                call ApplyMeldStrike(caster, target, level)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_ATTACKED then
            if GetAttacker() == caster then
                if LoadBoolean(HY, h, HY_KEY_ATTACK_STARTED) == false then
                    call SaveBoolean(HY, h, HY_KEY_ATTACK_STARTED, true)
                endif
            endif
        else
            if LoadInteger(HY, h, HY_KEY_TIMER_PHASE) == 0 then
                if LoadBoolean(HY, h, HY_KEY_ATTACK_STARTED) == false then
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                else
                    call SaveInteger(HY, h, HY_KEY_TIMER_PHASE, 1)
                endif
            else
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        endif
        set trig = null
        set target = null
        set caster = null
        set meldTrig = null
        return false
    endfunction

    private function RegisterStrikeMonitor takes unit caster, unit target, trigger meldTrig, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_ATTACKED)
        call TriggerRegisterTimerEvent(trig, 4., false)
        call TriggerRegisterTimerEvent(trig, .8, false)
        call TriggerAddCondition(trig, Condition(function OnStrikeMonitor))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TIMER_PHASE, 0)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveTriggerHandle(HY, h, HY_KEY_MELD_TRIG, meldTrig)
        set trig = null
    endfunction

    private function OnMeldUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_UNIT)
        local real x = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real y = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEventId() == EVENT_UNIT_SPELL_CAST or (GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED and GetAttacker() == caster and IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(caster)) == false) then
            if GetTriggerEventId() != EVENT_WIDGET_DEATH and GetTriggerEventId() != EVENT_UNIT_SPELL_CAST and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false then
                call RegisterStrikeMonitor(caster, GetTriggerUnit(), trig, level)
                call UnitRemoveAbility(caster, 'B08K')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
            if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEventId() == EVENT_UNIT_SPELL_CAST then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER then
            if (GetIssuedOrderId() == 851983 or GetIssuedOrderId() == 851971) and IsUnitEnemy(GetOrderTargetUnit(), GetOwningPlayer(GetTriggerUnit())) and IsUnitType(GetOrderTargetUnit(), UNIT_TYPE_STRUCTURE) == false then
                call RegisterStrikeMonitor(GetTriggerUnit(), GetOrderTargetUnit(), trig, level)
                call UnitRemoveAbility(caster, 'B08K')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        elseif GetTriggerEventId() != EVENT_PLAYER_UNIT_ATTACKED then
            if x != GetUnitX(caster) or y != GetUnitY(caster) then
                call UnitRemoveAbility(caster, 'B08K')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function MeldOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call DestroyEffect(AddSpecialEffectTarget("effects\\PurpleAura.mdx", caster, "origin"))
        call PlaySoundAtPosition(snd_Meld, GetUnitX(caster), GetUnitY(caster))
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_CAST)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerAddCondition(trig, Condition(function OnMeldUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_UNIT, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A0RV'))
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, GetUnitX(caster))
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, GetUnitY(caster))
        call IssueImmediateOrderById(caster, 851993)
        set trig = null
        set caster = null
    endfunction

endscope
