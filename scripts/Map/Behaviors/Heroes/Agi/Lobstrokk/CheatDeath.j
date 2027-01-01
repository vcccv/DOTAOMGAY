scope CheatDeath

    // 死亡欺诈 A34A
    private function ApplyDamage takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local unit u = LoadUnitHandle(HY, GetHandleId(t), 0)
        local unit damageSource = LoadUnitHandle(HY, GetHandleId(t), 1)
        local real damageValue = LoadReal(HY, GetHandleId(t), 0)
        call SetUnitInvulnerable(u, false)
        call UnitDamageTargetEx(damageSource, u, 2, damageValue)
        call DestroyTimerAndFlushHT_HY(t)
        set t = null
        set u = null
        set damageSource = null
    endfunction

    private function DelayDamage takes unit u, real MPR, unit damageSource returns nothing
        local timer t = CreateTimer()
        call TimerStart(t, 0, false, function ApplyDamage)
        call SaveUnitHandle(HY, GetHandleId(t), 0, u)
        call SaveUnitHandle(HY, GetHandleId(t), 1, damageSource)
        call SaveReal(HY, GetHandleId(t), 0, MPR)
        call SetUnitInvulnerable(u, true)
        set t = null
    endfunction

    private function RestorePassive takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local unit u = LoadUnitHandle(HY, GetHandleId(t), 0)
        call UnitAddPermanentAbility(u,'A34D')
        call SaveInteger(HY, GetHandleId(u),'DEAT', 2)
        call DestroyTimerAndFlushHT_HY(t)
        set t = null
        set u = null
    endfunction

    private function StartCooldown takes unit u, real cd returns nothing
        local timer t = CreateTimer()
        call TimerStart(t, cd, false, function RestorePassive)
        call SaveUnitHandle(HY, GetHandleId(t), 0, u)
        call UnitRemoveAbility(u,'A34D')
        call UnitRemoveAbility(u,'B0H7')
        call SaveInteger(HY, GetHandleId(u),'DEAT', 1)
        call IssueImmediateOrderById(u, 852478)
        set t = null
    endfunction

    private function OnDamaged takes nothing returns nothing
        local unit u
        local real damageValue
        local real YJX
        local real YVX
        local integer level
        local trigger t = GetTriggeringTrigger()
        local real MUR
        local real remainingDamage
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            set u = GetTriggerUnit()
            set damageValue = GetEventDamage()
            set YJX = GetWidgetLife(u)
            if not IsUnitBroken(u) then
                set MUR = GetUnitState(u, UNIT_STATE_MAX_LIFE)
                if YJX / MUR > .2 and YJX > 300 then
                    if damageValue >= YJX / 2 and UnitAlive(u) and GetUnitAbilityLevel(u,'B0H7') == 1 then
                        call CommonTextTag(GetUnitName(u) + " just Cheated Death!!", 5, u, .03, 255, 0, 0, 255)
                        set level = GetUnitAbilityLevel(u,'A34A')
                        set remainingDamage = damageValue *(.45 -0.05 * level)
                        if remainingDamage > 1000. then
                            set remainingDamage = 1000.
                        endif
                        if damageValue >= MUR then
                            call DelayDamage(u, remainingDamage, GetEventDamageSource())
                        else
                            call SetUnitToReduceDamage(u, damageValue - remainingDamage)
                        endif
                        call UnitDamageTargetEx(u, GetEventDamageSource(), 3, damageValue *(.55 + .05 * level))
                        call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(u),'h028', GetUnitX(u), GetUnitY(u), AngleBetweenXY(GetUnitX(u), GetUnitY(u), GetUnitX(GetEventDamageSource()), GetUnitY(GetEventDamageSource()))),'BTLF', .4)
                        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\DispelMagic\\DispelMagicTarget.mdl", u, "overhead"))
                    elseif damageValue > 1000. then
                        call SetUnitToReduceDamage(u, damageValue - 1000.)
                    endif
                endif
            endif
        endif
        set u = null
        set t = null
    endfunction

    function CheatDeathOnLearn takes nothing returns nothing
        local unit u = GetTriggerUnit()
        local trigger t = CreateTrigger()
        call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnDamaged))
        call UnitAddPermanentAbility(u,'A34D')
        call SaveBoolean(HY, GetHandleId(t), 0, false)
        set t = null
        set u = null
    endfunction

    function CheatDeathOnSpellEffect takes nothing returns nothing
        local unit u = GetTriggerUnit()
        local unit targetUnit = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer level = GetUnitAbilityLevel(u, GetSpellAbilityId())
        call StartCooldown(u, 14-level)
        call TriggerRegisterUnitEvent(t, targetUnit, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(t, 14-level, false)
        call TriggerAddCondition(t, Condition(function OnDamaged))
        call UnitAddPermanentAbility(targetUnit,'A34D')
        call SaveUnitHandle(HY, GetHandleId(t), 0, targetUnit)
        call SaveBoolean(HY, GetHandleId(t), 0, true)
        set t = null
        set targetUnit = null
        set u = null
    endfunction

    function CheatDeathOnSpellCast takes nothing returns nothing
        if IsUnitIllusion(GetSpellTargetUnit()) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "不能用于幻象")
        endif
    endfunction

endscope
