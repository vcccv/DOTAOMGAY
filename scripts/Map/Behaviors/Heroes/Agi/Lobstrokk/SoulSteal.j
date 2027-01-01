scope SoulSteal

    // 灵魂汲取 A1PH/A1RA
    private function SoulStealOnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, 2)
        local unit target = LoadUnitHandle(HY, h, 17)
        local unit dummy = LoadUnitHandle(HY, h, 19)
        local integer level = LoadInteger(HY, h, 5)
        local real range = 600. + GetUnitCastRangeBonus(caster)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(trig) > 28 or IsUnitSilenced(caster) or GetUnitDistanceEx(caster, target) > range or IsUnitVisibleToPlayer(target, GetOwningPlayer(caster)) == false then
            if not IsUnitEnemy(caster, GetOwningPlayer(target)) then
                call ToggleSkill.SetState(caster, 'A1RA', false)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call KillUnit(dummy)
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetTriggerEvalCount(trig) > 1 and GetSpellAbilityId() == 'A1RA' then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call ToggleSkill.SetState(caster, 'A1RA', false)
                call KillUnit(dummy)
            endif
        else
            if IsUnitEnemy(caster, GetOwningPlayer(target)) then
                call SetWidgetLife(caster, GetWidgetLife(caster) + level * 25. / 4.)
            else
                call SetWidgetLife(target, GetWidgetLife(target) + level * 25. / 4.)
            endif
        endif
        set trig = null
        set caster = null
        set target = null
        set dummy = null
        return false
    endfunction

    private function SoulStealOnFollow takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, 2)
        local unit target = LoadUnitHandle(HY, h, 17)
        local unit dummy = LoadUnitHandle(HY, h, 19)
        local boolean hasVisionDummy = HaveSavedHandle(HY, h, 21)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if hasVisionDummy then
                call RemoveUnit(LoadUnitHandle(HY, h, 21))
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if IsUnitEnemy(caster, GetOwningPlayer(target)) then
                call SetUnitX(dummy, GetUnitX(caster))
                call SetUnitY(dummy, GetUnitY(caster))
                call SetUnitX(LoadUnitHandle(HY, h, 21), GetUnitX(target))
                call SetUnitY(LoadUnitHandle(HY, h, 21), GetUnitY(target))
            else
                call SetUnitX(dummy, GetUnitX(target))
                call SetUnitY(dummy, GetUnitY(target))
            endif
        endif
        set trig = null
        set caster = null
        set target = null
        set dummy = null
        return false
    endfunction

    private function ExecuteSoulSteal takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A1PH')
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy
        if GetUnitTypeId(caster) == 'e00E' then
            if HaveSavedHandle(HY, GetHandleId(caster), 0) then
                set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
            else
                set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
            endif
        endif
        if IsUnitEnemy(caster, GetOwningPlayer(target)) then
            set dummy = CreateUnit(GetOwningPlayer(caster), 'u01G', 0, 0, 0)
            call UnitAddAbility(dummy, 'A04L')
            call SetUnitAbilityLevel(dummy, 'A04L', level)
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
            call IssueTargetOrderById(dummy, 852487, target)
        else
            call ToggleSkill.SetState(caster, 'A1RA', true)
            set dummy = CreateUnit(NeutralCreepPlayer, 'u01G', 0, 0, 0)
            call SetUnitUserData(dummy, GetPlayerId(GetOwningPlayer(caster)))
            call UnitAddAbility(dummy, 'A04L')
            call SetUnitAbilityLevel(dummy, 'A04L', level)
            call SetUnitX(dummy, GetUnitX(target))
            call SetUnitY(dummy, GetUnitY(target))
            call U1V(dummy, 852487, caster)
        endif
        call TriggerRegisterTimerEvent(trig, .25, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function SoulStealOnTick))
        call SaveUnitHandle(HY, h, 2, caster)
        call SaveUnitHandle(HY, h, 17, target)
        call SaveUnitHandle(HY, h, 19, dummy)
        call SaveInteger(HY, h, 5, level)
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .01, true)
        call TriggerRegisterDeathEvent(trig, dummy)
        call TriggerAddCondition(trig, Condition(function SoulStealOnFollow))
        call SaveUnitHandle(HY, h, 2, caster)
        call SaveUnitHandle(HY, h, 17, target)
        call SaveUnitHandle(HY, h, 19, dummy)
        if IsUnitEnemy(target, GetOwningPlayer(caster)) then
            call SaveUnitHandle(HY, h, 21, CreateUnit(GetOwningPlayer(caster), 'hBST', GetUnitX(target), GetUnitY(target), 0))
        endif
        set caster = null
        set target = null
        set trig = null
        set dummy = null
    endfunction

    function SoulStealOnSpellEffect takes nothing returns boolean
        if GetUnitTypeId(GetSpellTargetUnit()) != 'n00L' and (IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit())) then
            call ExecuteSoulSteal()
        endif
        return false
    endfunction

endscope
