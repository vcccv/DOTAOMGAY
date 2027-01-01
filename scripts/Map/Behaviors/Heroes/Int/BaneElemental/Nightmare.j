scope Nightmare

    //***************************************************************************
    //*
    //*  噩梦
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_NIGHTMARE = GetHeroSKillIndexBySlot(HERO_INDEX_BANE_ELEMENTAL, 3)

        private constant integer NIGHTMARE_ABILITY_ID = 'A04Y'
        private constant integer NIGHTMARE_END_ABILITY_ID = 'A2O9'
        private constant integer NIGHTMARE_BUFF_ID = 'B02F'

        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_OWNER = 30
        private constant integer HY_KEY_CASTER_PLAYER = 54
        private constant integer HY_KEY_TIMER_CASTER = 0
        private constant integer HY_KEY_TIMER_TARGET = 1
    endglobals

    // 禁止对启用禁用帮助（disablehelp，键 139）的友军施放噩梦
    function NightmareOnSpellCast takes nothing returns boolean
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if IsUnitType(caster, UNIT_TYPE_HERO) then
            if GetOwningPlayer(caster) != GetOwningPlayer(target) and IsUnitAlly(target, GetOwningPlayer(caster)) and LoadBoolean(HY, GetHandleId(GetOwningPlayer(target)), 139) then
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n038'))
            endif
        endif

        set caster = null
        set target = null
        return false
    endfunction

    private function RestoreNightmareVision takes unit owner returns nothing
        local integer uh = GetHandleId(owner)
        local unit visionDummy

        call UnitRemoveAbility(owner, 'A37S')
        call UnitRemoveAbility(owner, 'A3C9')
        call UnitAddAbilityToTimed(owner, 'A3CA', 1, 1, 'A3CA')
        if HaveSavedHandle(HY, uh, 'VisD') then
            set visionDummy = LoadUnitHandle(HY, uh, 'VisD')
            call UnitRemoveAbility(visionDummy, 'A37S')
            call UnitRemoveAbility(visionDummy, 'A3C9')
            call UnitAddAbilityToTimed(visionDummy, 'A3CA', 1, 1, 'A3CA')
            set visionDummy = null
        endif
    endfunction

    private function OnNightmareTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local player casterPlayer = LoadPlayerHandle(HY, h, HY_KEY_CASTER_PLAYER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit transferDummy = null
        local boolean isTimerTick = GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED
        local integer ticks

        if GetUnitAbilityLevel(owner, NIGHTMARE_BUFF_ID) == 0 then
            if GetUnitAbilityLevel(owner, NIGHTMARE_ABILITY_ID) > 0 then
                call ToggleSkill.SetState(owner, NIGHTMARE_ABILITY_ID, false)
            endif
            call RestoreNightmareVision(owner)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif not isTimerTick and GetTriggerUnit() == owner then
            // 攻击噩梦中的单位会唤醒目标并将噩梦转移给攻击者
            if GetUnitAbilityLevel(owner, NIGHTMARE_ABILITY_ID) > 0 then
                call ToggleSkill.SetState(owner, NIGHTMARE_ABILITY_ID, false)
            endif
            call UnitRemoveAbility(owner, NIGHTMARE_BUFF_ID)
            set transferDummy = CreateUnit(casterPlayer, 'e00E', GetUnitX(owner), GetUnitY(owner), 0)
            call UnitAddPermanentAbility(transferDummy, NIGHTMARE_ABILITY_ID)
            call RestoreNightmareVision(owner)
            call SetUnitAbilityLevel(transferDummy, NIGHTMARE_ABILITY_ID, level)
            call IssueTargetOrderById(transferDummy, 852227, GetAttacker())
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif isTimerTick then
            set ticks = LoadInteger(HY, h, HY_KEY_TICKS) + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if ticks == 9 then
                call UnitRemoveAbility(owner, 'A3C9')
                if HaveSavedHandle(HY, GetHandleId(owner), 'VisD') then
                    call UnitRemoveAbility(LoadUnitHandle(HY, GetHandleId(owner), 'VisD'), 'A3C9')
                endif
            endif
            if ModuloInteger(ticks, 10) == 0 then
                if GetUnitState(owner, UNIT_STATE_LIFE) > 21 then
                    call SetUnitState(owner, UNIT_STATE_LIFE, GetUnitState(owner, UNIT_STATE_LIFE) - 20)
                else
                    if GetUnitAbilityLevel(owner, NIGHTMARE_ABILITY_ID) > 0 then
                        call ToggleSkill.SetState(owner, NIGHTMARE_ABILITY_ID, false)
                    endif
                    call UnitRemoveAbility(owner, NIGHTMARE_BUFF_ID)
                    call RestoreNightmareVision(owner)
                    call UnitDamageTargetEx(caster, owner, 1, 50)
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                endif
            endif
        endif

        set trig = null
        set casterPlayer = null
        set transferDummy = null
        set owner = null
        set caster = null
        return false
    endfunction

    private function ApplyNightmare takes unit caster, unit target returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer uh = GetHandleId(target)
        local unit visionDummy

        call SaveUnitHandle(HY, h, HY_KEY_OWNER, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(caster))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, NIGHTMARE_ABILITY_ID))
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnNightmareTick))

        if GetUnitAbilityLevel(target, NIGHTMARE_ABILITY_ID) > 0 then
            call ToggleSkill.SetState(target, NIGHTMARE_ABILITY_ID, true)
        endif

        // 降低目标视野（A37S -2000，A3C9 -9999）
        call UnitAddAbility(target, 'A37S')
        call UnitAddAbility(target, 'A3C9')
        if HaveSavedHandle(HY, uh, 'VisD') then
            set visionDummy = LoadUnitHandle(HY, uh, 'VisD')
            call UnitAddAbility(visionDummy, 'A37S')
            call UnitAddAbility(visionDummy, 'A3C9')
            set visionDummy = null
        endif

        // DMV 为公用标记，屏蔽 0 伤害唤醒/消耗触发
        set DMV = true
        call UnitDamageTargetEx(caster, target, 2, 0)
        set DMV = false

        set trig = null
    endfunction

    private function OnApplyNightmareExpired takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local integer h = GetHandleId(expired)

        call ApplyNightmare(LoadUnitHandle(HY, h, HY_KEY_TIMER_CASTER), LoadUnitHandle(HY, h, HY_KEY_TIMER_TARGET))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(expired)

        set expired = null
    endfunction

    function NightmareOnSpellEffect takes nothing returns nothing
        local timer tm
        local integer h
        local unit target = GetSpellTargetUnit()

        if not IsUnitCourier(target) and not UnitHasSpellShield(target) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call TimerStart(tm, 0, false, function OnApplyNightmareExpired)
            call SaveUnitHandle(HY, h, HY_KEY_TIMER_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TIMER_TARGET, target)
            set tm = null
        endif

        set target = null
    endfunction

    private function OnEndNightmareExpired takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local unit owner = LoadUnitHandle(ObjectHashTable, GetHandleId(expired), 0)

        call UnitRemoveAbility(owner, NIGHTMARE_BUFF_ID)
        call DestroyTimerAndFlushHT_P(expired)

        set expired = null
        set owner = null
    endfunction

    private function OnEndNightmareOrder takes nothing returns boolean
        local timer tm = null
        local unit owner = GetTriggerUnit()

        if GetIssuedOrderId() == GetAbilityOrderId(NIGHTMARE_END_ABILITY_ID) and GetUnitAbilityLevel(owner, NIGHTMARE_END_ABILITY_ID) > 0 then
            set tm = CreateTimer()
            call TimerStart(tm, 0, false, function OnEndNightmareExpired)
            call SaveUnitHandle(ObjectHashTable, GetHandleId(tm), 0, owner)
            set tm = null
        endif

        set owner = null
        return false
    endfunction

    function NightmareOnInitializer takes nothing returns nothing
        local trigger trig = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(trig, Condition(function OnEndNightmareOrder))

        set trig = null
    endfunction

endscope
