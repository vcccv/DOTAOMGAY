scope DoomCurse

    //***************************************************************************
    //*
    //*  末日
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DOOM = GetHeroSKillIndexBySlot(HERO_INDEX_DOOM, 4)

        private constant integer HY_KEY_NORMAL_CASTER = 0
        private constant integer HY_KEY_NORMAL_TARGET = 1
        private constant integer HY_KEY_NORMAL_DPS = 0
        private constant integer HY_KEY_NORMAL_FIRST = 0

        private constant integer HY_KEY_SCEPTER_CASTER = 2
        private constant integer HY_KEY_SCEPTER_DPS = 5
        private constant integer HY_KEY_SCEPTER_TARGET = 17
        private constant integer HY_KEY_SCEPTER_TICKS = 34
    endglobals

    private function OnNormalTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_NORMAL_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_NORMAL_TARGET)

        if GetUnitAbilityLevel(target, 'A464') == 0 or IsUnitDeath(target) then
            call PauseTimer(tm)
            call DestroyTimer(tm)
            call FlushChildHashtable(HY, h)
        else
            call UnitDamageTargetEx(caster, target, 7, LoadReal(HY, h, HY_KEY_NORMAL_DPS))
        endif

        if LoadBoolean(HY, h, HY_KEY_NORMAL_FIRST) then
            call RemoveSavedBoolean(HY, h, HY_KEY_NORMAL_FIRST)
            call TimerStart(tm, 1, true, function OnNormalTick)
        endif

        set caster = null
        set target = null
        set tm = null
    endfunction

    private function StartNormalBurn takes unit caster, unit target returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)

        call TimerStart(tm, 0, false, function OnNormalTick)
        call SaveUnitHandle(HY, h, HY_KEY_NORMAL_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_NORMAL_TARGET, target)
        call SaveReal(HY, h, HY_KEY_NORMAL_DPS, GetUnitAbilityLevel(caster, 'A0MU') * 25. + 5.)
        call SaveBoolean(HY, h, HY_KEY_NORMAL_FIRST, true)
        set tm = null
    endfunction

    private function ApplyDoom takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy

        if IsUnitType(target, UNIT_TYPE_HERO) then
            call UnitAddAbilityToTimed(target, 'A464', 1, 14, 'B464')
            call BWR(target, 'B464', 14)
            call StartNormalBurn(caster, target)
        else
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddAbility(dummy, 'A465')
            call SetUnitAbilityLevel(dummy, 'A465', GetUnitAbilityLevel(caster, 'A0MU'))
            call IssueTargetOrderById(dummy, 852583, target)
            set dummy = null
        endif

        if S3V(target) then
            call IssueImmediateOrderById(target, 851972)
        endif

        set caster = null
        set target = null
    endfunction

    function DoomOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()

        if not UnitHasSpellShield(target) then
            call GCX(target)
            call ApplyDoom()
        endif
        set target = null
    endfunction

    private function OnUpgradedTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_SCEPTER_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_SCEPTER_TARGET)
        local integer ticks = LoadInteger(HY, h, HY_KEY_SCEPTER_TICKS)

        if GetUnitDistanceEx(caster, target) > 900 or IsUnitDeath(caster) then
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_SCEPTER_TICKS, ticks)
        endif
        if ModuloInteger(GetTriggerEvalCount(trig), 10) == 1 then
            call UnitDamageTargetEx(caster, target, 7, LoadReal(HY, h, HY_KEY_SCEPTER_DPS))
        endif
        if ticks > 150 or (GetUnitAbilityLevel(target, 'BNdo') == 0 and GetTriggerEvalCount(trig) > 2) then
            call UnitRemoveAbility(target, 'BNdo')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call CIO(target, 0.10)
        endif

        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyUpgradedDoom takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)

        call UnitRemoveAbility(target, 'A464')
        call UnitRemoveAbility(target, 'B464')
        call UnitRemoveAbility(target, 'BNdo')
        call GCX(target)
        call TriggerRegisterTimerEvent(trig, .1, true)
        call CIO(target, 0.11)
        call TriggerAddCondition(trig, Condition(function OnUpgradedTick))
        call SaveUnitHandle(HY, h, HY_KEY_SCEPTER_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_SCEPTER_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_SCEPTER_TICKS, 0)
        call SaveReal(HY, h, HY_KEY_SCEPTER_DPS, 20 + 30 * GetUnitAbilityLevel(caster, 'A0A2'))
        call UnitAddAbility(dummy, 'A466')
        call SetUnitAbilityLevel(dummy, 'A466', GetUnitAbilityLevel(caster, 'A0A2'))
        call IssueTargetOrderById(dummy, 852583, target)

        set dummy = null
        set caster = null
        set target = null
        set trig = null
    endfunction

    function DoomUpgradedOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyUpgradedDoom()
        endif
    endfunction

endscope
