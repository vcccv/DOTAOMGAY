scope ArcLightning

    //***************************************************************************
    //*
    //*  弧形闪电
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ARC_LIGHTNING = GetHeroSKillIndexBySlot(HERO_INDEX_ZEUS, 1)

        private constant integer ARC_LIGHTNING_ABILITY_ID = 'A020'
        private constant integer ARC_LIGHTNING_DUMMY_ID = 'e02C'
        private constant integer ARC_LIGHTNING_CHAIN_ID = 'A1FM'

        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_DUMMY = 19
    endglobals

    // 马甲跟随施法者，确保连锁闪电发射点保持在英雄当前位置
    private function OnFollowCasterTick takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local integer h = GetHandleId(expired)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS) + 1

        call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
        call SetUnitX(dummy, GetUnitX(caster))
        call SetUnitY(dummy, GetUnitY(caster))
        if ticks > 80 then
            call FlushChildHashtable(HY, h)
            call PauseTimer(expired)
            call DestroyTimer(expired)
        endif

        set expired = null
        set caster = null
        set dummy = null
    endfunction

    private function LaunchArcLightning takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), ARC_LIGHTNING_DUMMY_ID, GetUnitX(caster), GetUnitY(caster), 0)
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)

        call UnitAddPermanentAbility(dummy, ARC_LIGHTNING_CHAIN_ID)
        call SetUnitAbilityLevel(dummy, ARC_LIGHTNING_CHAIN_ID, GetUnitAbilityLevel(caster, ARC_LIGHTNING_ABILITY_ID))
        call IssueTargetOrderById(dummy, 852119, target)
        call UnitApplyTimedLife(dummy, 'BTLF', 10)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call TimerStart(tm, .05, true, function OnFollowCasterTick)

        set caster = null
        set target = null
        set dummy = null
        set tm = null
    endfunction

    function ArcLightningOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchArcLightning()
        endif
    endfunction

endscope
