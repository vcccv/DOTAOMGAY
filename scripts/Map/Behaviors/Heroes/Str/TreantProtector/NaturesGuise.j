scope NaturesGuise

    //***************************************************************************
    //*
    //*  大自然的掩护
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_NATURES_GUISE = GetHeroSKillIndexBySlot(HERO_INDEX_TREANT_PROTECTOR, 1)

        private constant integer HT_KEY_TARGET = 0
        private constant integer HT_KEY_REMAINING = 0
        private constant integer HT_KEY_GRACE_TICKS = 1
        private constant integer HT_KEY_LEVEL = 2
        private constant integer HT_KEY_IS_SELF_CAST = 0
    endglobals

    private function BreakInvisibility takes unit owner returns nothing
        if GetUnitAbilityLevel(owner, 'A23N') > 0 then
            call SaveBoolean(ObjectHashTable, GetHandleId(owner), StringHash("TreeInvisibility"), false)
            call UnitRemoveAbility(owner, 'B021')
            call UnitRemoveAbility(owner, 'B0E9')
            call UnitRemoveAbility(owner, 'A1GA')
            call UnitRemoveAbility(owner, 'A23N')
        endif
    endfunction

    function NaturesGuiseOnAttackHit takes nothing returns nothing
        call BreakInvisibility(DESource)
    endfunction

    function NaturesGuiseOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("NaturesGuiseOnAttackHit", -1)
    endfunction

    private function OnStealthTick takes nothing returns nothing
        local unit dummy = null
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer remaining = LoadInteger(ObjectHashTable, h, HT_KEY_REMAINING)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        local boolean lostBuff = GetUnitAbilityLevel(target, 'B021') == 0
        local boolean nearTree = IsPointHaveTreeInRange(GetWidgetX(target), GetWidgetY(target), 375)
        local integer graceTicks

        if LoadBoolean(ObjectHashTable, GetHandleId(target), StringHash("TreeInvisibility")) and LoadBoolean(ObjectHashTable, h, HT_KEY_IS_SELF_CAST) and lostBuff and nearTree and remaining > 1 then
            set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetWidgetX(target), GetWidgetY(target), 0)
            call UnitAddAbility(dummy, 'A01Z')
            call SetUnitAbilityLevel(dummy, 'A01Z', LoadInteger(ObjectHashTable, h, HT_KEY_LEVEL))
            call L6X(target)
            call IssueTargetOrderById(dummy, 852069, target)
            call SaveInteger(ObjectHashTable, h, HT_KEY_REMAINING, remaining - 1)
            set dummy = null
            set target = null
            set tm = null
            return
        endif

        if remaining == 0 or IsUnitDeath(target) or lostBuff or LoadBoolean(ObjectHashTable, GetHandleId(target), StringHash("TreeInvisibility")) == false then
            call SaveBoolean(ObjectHashTable, h, HT_KEY_IS_SELF_CAST, false)
            call UnitRemoveAbility(target, 'B0E9')
            call UnitRemoveAbility(target, 'B021')
            call UnitRemoveAbility(target, 'A1GA')
            call UnitRemoveAbility(target, 'A23N')
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            set target = null
            return
        endif

        call SaveInteger(ObjectHashTable, h, HT_KEY_REMAINING, remaining - 1)
        if nearTree then
            call SaveInteger(ObjectHashTable, h, HT_KEY_GRACE_TICKS, 0)
        else
            set graceTicks = LoadInteger(ObjectHashTable, h, HT_KEY_GRACE_TICKS)
            if graceTicks == 9 then
                call UnitRemoveAbility(target, 'B0E9')
                call UnitRemoveAbility(target, 'B021')
                call UnitRemoveAbility(target, 'A23N')
                call UnitRemoveAbility(target, 'A1GA')
                call DestroyTimerAndFlushHT_P(tm)
            else
                call SaveInteger(ObjectHashTable, h, HT_KEY_GRACE_TICKS, graceTicks + 1)
            endif
        endif

        set tm = null
        set target = null
    endfunction

    private function OnFadeExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)

        if UnitAlive(target) and GetUnitAbilityLevel(target, 'B021') > 0 then
            call L6X(target)
            call UnitAddPermanentAbility(target, 'A1GA')
            call TimerStart(tm, .1, true, function OnStealthTick)
            call SaveInteger(ObjectHashTable, h, HT_KEY_REMAINING, LoadInteger(ObjectHashTable, h, HT_KEY_REMAINING) - 20)
            call SaveBoolean(ObjectHashTable, h, HT_KEY_IS_SELF_CAST, true)
            call SaveBoolean(ObjectHashTable, GetHandleId(target), StringHash("TreeInvisibility"), true)
            set tm = null
            set target = null
            return
        endif

        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
        set target = null
    endfunction

    private function OnCancelBuff takes nothing returns nothing
        local timer tm = GetExpiredTimer()

        call UnitRemoveAbility(LoadUnitHandle(ObjectHashTable, GetHandleId(tm), HT_KEY_TARGET), 'B021')
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
    endfunction

    function NaturesGuiseOnSpellEffect takes nothing returns nothing
        local unit caster = null
        local unit target = GetSpellTargetUnit()
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local integer level

        if IsPointHaveTreeInRange(GetWidgetX(target), GetWidgetY(target), 375) == false then
            call TimerStart(tm, 0, false, function OnCancelBuff)
            call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
            call UnitRemoveAbility(target, 'B021')
            set target = null
            set tm = null
            return
        endif

        set caster = GetTriggerUnit()
        set level = GetUnitAbilityLevel(caster, 'A01Z')
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call SaveInteger(ObjectHashTable, h, HT_KEY_REMAINING, level * 150)
        call SaveInteger(ObjectHashTable, h, HT_KEY_GRACE_TICKS, 0)
        call SaveInteger(ObjectHashTable, h, HT_KEY_LEVEL, level)
        call SaveBoolean(ObjectHashTable, h, HT_KEY_IS_SELF_CAST, false)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Invisibility\\InvisibilityTarget.mdl", target, "chest"))
        call UnitAddPermanentAbility(target, 'A23N')

        if caster == target then
            call TimerStart(tm, 2, false, function OnFadeExpired)
            set target = null
            set caster = null
            set tm = null
            return
        endif

        call TimerStart(tm, .1, true, function OnStealthTick)
        set target = null
        set caster = null
        set tm = null
    endfunction

endscope
