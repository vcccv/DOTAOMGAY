scope PhantomStrike

    globals
        private constant integer HY_KEY_DELAY_CASTER = 0
        private constant integer HY_KEY_DELAY_TARGET = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_ATTACK_COUNT = 34
    endglobals

    private function OnAttackOrExpire takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer count = LoadInteger(HY, h, HY_KEY_ATTACK_COUNT)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitAbilityLevel(caster, 'A1CO') == 0 then
            call UnitRemoveAbility(caster, 'A1CO')
            call UnitRemoveAbility(caster, 'B1CO')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
            if GetAttacker() == caster then
                if GetTriggerUnit() != target then
                    call UnitRemoveAbility(caster, 'A1CO')
                    call UnitRemoveAbility(caster, 'B1CO')
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                else
                    set count = count + 1
                    call SaveInteger(HY, h, HY_KEY_ATTACK_COUNT, count)
                    if count == 4 then
                        call UnitRemoveAbility(caster, 'A1CO')
                        call UnitRemoveAbility(caster, 'B1CO')
                        call FlushChildHashtable(HY, h)
                        call DestroyTrigger(trig)
                    endif
                endif
            endif
        else
            call UnitRemoveAbility(caster, 'A1CO')
            call UnitRemoveAbility(caster, 'B1CO')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ExecuteStrike takes unit caster, unit target returns nothing
        local trigger trig
        local integer h
        call DestroyEffect(AddSpecialEffect("war3mapImported\\PhantomStrike.mdx", GetUnitX(caster), GetUnitY(caster)))
        call SetUnitX(caster, GetUnitX(target))
        call SetUnitY(caster, GetUnitY(target))
        if IsUnitEnemy(caster, GetOwningPlayer(target)) then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call UnitAddPermanentAbility(caster, 'A1CO')
            call WPE(caster, target)
            call TriggerRegisterTimerEvent(trig, 3, false)
            call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ATTACKED)
            call TriggerRegisterDeathEvent(trig, caster)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnAttackOrExpire))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        endif
        set trig = null
    endfunction

    private function OnDelayedStrike takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_DELAY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_DELAY_TARGET)
        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        call ExecuteStrike(caster, target)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
        set target = null
        set caster = null
    endfunction

    function PhantomStrikeOnSpellEffect takes nothing returns nothing
        local timer tm = null
        local integer h
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_TARGET, GetSpellTargetUnit())
            call TimerStart(tm, 0, false, function OnDelayedStrike)
            set tm = null
        endif
    endfunction

endscope
