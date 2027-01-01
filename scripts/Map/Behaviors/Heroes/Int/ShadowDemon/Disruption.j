scope Disruption

    //***************************************************************************
    //*
    //*  崩裂禁锢
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DISRUPTION = GetHeroSKillIndexBySlot(HERO_INDEX_SHADOW_DEMON, 1)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_EFFECT = 32
    endglobals

    function DisruptionOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        // 共享 HY 键 139（玩家禁用帮助标志）
        if target != caster and IsUnitAlly(target, GetOwningPlayer(caster)) and LoadBoolean(HY, GetHandleId(GetOwningPlayer(target)), 139) then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n038'))
        endif

        set caster = null
        set target = null
    endfunction

    private function DisruptionOnIllusionSummon takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit illusion = GetSummonedUnit()

        if GetTriggerEventId() != EVENT_PLAYER_UNIT_SUMMON then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetUnitAbilityLevel(illusion, 'B0DA') > 0 and GetOwningPlayer(GetSummoningUnit()) == GetOwningPlayer(caster) then
            if IsUnitAlly(target, GetOwningPlayer(caster)) then
                call SelectUnitAddForPlayer(illusion, GetOwningPlayer(caster))
            else
                call IssueTargetOrderById(illusion, 851983, target)
            endif
        endif

        set t = null
        set caster = null
        set target = null
        set illusion = null
        return false
    endfunction

    private function DisruptionOnTimeout takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
        call SaveInteger(HY, GetHandleId(target), SHADOW_DEMON_HY_KEY_DISRUPTED_STATE, 2)

        call UnitDecInvulnerableCount(target)
        call UnitDecStunCount(target)
        call UnitDecHideExCount(target)

        call RemoveSavedHandle(HY, GetHandleId(target), SHADOW_DEMON_HY_KEY_DISRUPTED_TARGET)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        if GetTriggerEventId() != EVENT_WIDGET_DEATH then
            call ClearSelectionForPlayer(GetOwningPlayer(target))
            call SelectUnitAddForPlayer(target, GetOwningPlayer(target))
            call PlaySoundAtPosition(snd_DisruptionEnd, GetUnitX(target), GetUnitY(target))
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 3, false)
            call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SUMMON)
            call TriggerAddCondition(t, Condition(function DisruptionOnIllusionSummon))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call UnitAddPermanentAbility(dummy, 'A1S5')
            // 共享 HY 键 '0ILU'（幻象源单位）
            if IsUnitIllusion(target) then
                call SaveUnitHandle(HY, GetHandleId(dummy), '0ILU', LoadUnitHandle(HY, GetHandleId(target), '0ILU'))
            else
                call SaveUnitHandle(HY, GetHandleId(dummy), '0ILU', target)
            endif
            call SetUnitAbilityLevel(dummy, 'A1S5', level)
            call IssueTargetOrderById(dummy, 852274, target)
            call IssueTargetOrderById(dummy, 852274, target)
        endif

        set t = null
        set caster = null
        set dummy = null
        set target = null
        return false
    endfunction

    private function StartDisruption takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit visionDummy = CreateUnit(GetOwningPlayer(target), 'o019', GetUnitX(target), GetUnitY(target), 0)

        call UnitApplyTimedLife(visionDummy, 'BTLF', 2.6)
        if not IsUnitAlly(target, GetOwningPlayer(caster)) then
            set visionDummy = CreateUnit(GetOwningPlayer(caster), 'o019', GetUnitX(target), GetUnitY(target), 0)
            call UnitApplyTimedLife(visionDummy, 'BTLF', 2.6)
        endif

        call UnitIncInvulnerableCount(target)
        call UnitIncHideExCount(target)
        call UnitIncStunCountSafe(target)

        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffect("war3mapImported\\WILLTHEALMIGHTY-Void5.mdx", GetUnitX(target), GetUnitY(target)))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TriggerRegisterTimerEvent(t, 2.5, false)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function DisruptionOnTimeout))
        call SaveUnitHandle(HY, GetHandleId(caster), SHADOW_DEMON_HY_KEY_DISRUPTED_TARGET, target)
        call SaveInteger(HY, GetHandleId(target), SHADOW_DEMON_HY_KEY_DISRUPTED_STATE, 1)

        set caster = null
        set target = null
        set t = null
        set visionDummy = null
    endfunction

    function DisruptionOnSpellEffect takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartDisruption()
        endif
    endfunction

endscope
