
scope EchoStomp

    globals
        constant integer SKILL_INDEX_ECHO_STOMP = GetHeroSKillIndexBySlot(HERO_INDEX_TAUREN_CHIEFTAIN, 1)

        private constant integer HY_KEY_SLEEP_LEVEL = 0
        private constant integer HY_KEY_SLEEP_TARGET = 0
        private constant integer HY_KEY_SLEEP_TICKS = 100
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_SPIRIT = 335
        private constant integer HY_KEY_IS_TEMP_SPIRIT = 336
        private constant integer HY_KEY_CHANNEL_ENDED = 337
        private real enumStompDamage
        private integer enumStompDamageType
    endglobals

    private function ApplySleepRefresh takes unit target returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddAbility(dummy, 'A325')
        call IssueTargetOrderById(dummy, 852095, target)
        set dummy = null
    endfunction

    private function OnSleepMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer ticks = LoadInteger(HY, h, HY_KEY_SLEEP_TICKS)
        local integer level = LoadInteger(HY, h, HY_KEY_SLEEP_LEVEL)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if IsPlayerValid(GetOwningPlayer(GetEventDamageSource())) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetEventDamageSource())) then
                call UnitRemoveAbility(GetTriggerUnit(), 'B0BM')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        else
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_SLEEP_TICKS, ticks)
            if ticks > level * 2 then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(GetTriggeringTrigger())
            else
                call ApplySleepRefresh(LoadUnitHandle(HY, h, HY_KEY_SLEEP_TARGET))
            endif
        endif
        set trig = null
        return false
    endfunction

    private function OnSleepTargetFilter takes nothing returns boolean
        local trigger trig = null
        local unit target = GetFilterUnit()
        if IsUnitEnemy(target, Temp__Player) and not IsUnitWard(target) and GetUnitAbilityLevel(target, 'B0BM') > 0 then
            set trig = CreateTrigger()
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerRegisterTimerEvent(trig, .5, true)
            call TriggerRegisterTimerEvent(trig, 0, false)
            call TriggerAddCondition(trig, Condition(function OnSleepMonitor))
            call SaveInteger(HY, GetHandleId(trig), HY_KEY_SLEEP_LEVEL, TempInt)
            call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_SLEEP_TARGET, target)
            set trig = null
        endif
        set target = null
        return false
    endfunction

    private function OnSleepCheckDelay takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        set Temp__Player = LoadPlayerHandle(ObjectHashTable, h, 0)
        set TempInt = LoadInteger(ObjectHashTable, h, 0)
        call GroupEnumUnitsInRange(AK, LoadReal(ObjectHashTable, h, 0), LoadReal(ObjectHashTable, h, 1), 1000, Condition(function OnSleepTargetFilter))
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
    endfunction

    private function OnStompDamageFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        if IsUnitEnemy(target, Temp__Player) and not IsUnitWard(target) and IsUnitMagicImmune(target) == false and UnitAlive(target) and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false then
            call UnitDamageTargetEx(I_X(Temp__ArrayUnit[0]), target, enumStompDamageType, enumStompDamage)
            call UnitShareVision(target, Temp__Player, true)
            call IssueTargetOrderById(Temp__ArrayUnit[1], 852095, target)
            call UnitShareVision(target, Temp__Player, false)
        endif
        set target = null
        return false
    endfunction

    private function OnSpiritStompFilter takes nothing returns boolean
        local integer h
        local unit fxDummy = null
        local unit spirit = GetFilterUnit()
        local real x
        local real y
        if GetUnitTypeId(spirit) == 'h07U' then
            set h = GetHandleId(spirit)
            if LoadBoolean(ObjectHashTable, 'A1AA', h) then
                set x = GetWidgetX(spirit)
                set y = GetWidgetY(spirit)
                set fxDummy = CreateUnit(GetOwningPlayer(spirit), 'h07Z', x, y, 0)
                call SetUnitTimeScale(fxDummy, 2.5)
                call UnitApplyTimedLife(fxDummy, 'BTLF', 2)
                call GroupEnumUnitsInArea(BK, x, y, 500, Condition(function OnStompDamageFilter))
                call SaveBoolean(ObjectHashTable, 'A1AA', h, false)
                call SaveBoolean(ObjectHashTable, h, 'A1AA', false)
                call SetUnitAnimationByIndex(spirit, 3)
                set fxDummy = null
            endif
        endif
        set spirit = null
        return false
    endfunction

    // 回音重踏吟唱完成
    function EchoStompOnSpellFinish takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local real x = GetWidgetX(caster)
        local real y = GetWidgetY(caster)
        local unit fxDummy = CreateUnit(GetOwningPlayer(caster), 'h07Z', x, y, 0)
        local integer h = GetHandleId(tm)
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(Temp__Player)]
        endif
        call SetUnitTimeScale(fxDummy, 2.5)
        call UnitApplyTimedLife(fxDummy, 'BTLF', 2)
        set Temp__Player = GetOwningPlayer(caster)
        set Temp__ArrayUnit[0] = caster
        set Temp__ArrayUnit[1] = CreateUnit(Temp__Player, 'e00E', x, y, 0)
        // A1A9只负责睡眠接管前的0.7秒短晕，始终保留一级。
        set enumStompDamage = 70. + 10. * GetUnitAbilityLevel(caster, 'A1AA')
        set enumStompDamageType = 2 // 本体物理
        call UnitAddAbility(Temp__ArrayUnit[1], 'A1A9')
        call GroupEnumUnitsInArea(AK, x, y, 500, Condition(function OnStompDamageFilter))
        set enumStompDamageType = 1 // 先祖之魂魔法
        call GroupEnumUnitsOfPlayer(AK, GetOwningPlayer(caster), Condition(function OnSpiritStompFilter))
        call SavePlayerHandle(ObjectHashTable, h, 0, Temp__Player)
        call SaveReal(ObjectHashTable, h, 0, x)
        call SaveInteger(ObjectHashTable, h, 0, GetUnitAbilityLevel(caster, 'A1AA'))
        call SaveReal(ObjectHashTable, h, 1, y)
        call SaveUnitHandle(ObjectHashTable, h, 2, caster)
        call TimerStart(tm, .65, false, function OnSleepCheckDelay)
        set fxDummy = null
        set caster = null
        set tm = null
    endfunction

    private function OnChannelSync takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit spirit = LoadUnitHandle(HY, h, HY_KEY_SPIRIT)
        local boolean isTempSpirit = LoadBoolean(HY, h, HY_KEY_IS_TEMP_SPIRIT)
        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST then
            call SaveInteger(HY, GetHandleId(caster), 4269, 2)
            call SaveBoolean(HY, GetHandleId(spirit), HY_KEY_CHANNEL_ENDED, true)
            call SaveBoolean(ObjectHashTable, GetHandleId(spirit), 'A1AA', false)
            call IssueImmediateOrderById(spirit, 851972)
            if not IsUnitDummy(spirit) then
                call SetUnitAnimation(spirit, "stand")
            else
                call SetUnitAnimationByIndex(spirit, 3)
            endif
            if isTempSpirit then
                call ShowUnit(spirit, false)
                call KillUnit(spirit)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if isTempSpirit then
                call SetUnitFacing(spirit, GetUnitFacing(caster))
            endif
        endif
        set trig = null
        set spirit = null
        set caster = null
        return false
    endfunction

    private function StartSpiritChannel takes unit spirit, unit caster, boolean isTempSpirit returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call UnitRemoveAbility(spirit, 'A2LK')
        call SetUnitAnimation(spirit, "spell slam")
        call QueueUnitAnimation(spirit, "spell slam")
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT, spirit)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        if isTempSpirit then
            call SaveBoolean(HY, h, HY_KEY_IS_TEMP_SPIRIT, true)
            call TriggerRegisterTimerEvent(trig, .1, true)
        endif
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(trig, Condition(function OnChannelSync))
        set h = GetHandleId(spirit)
        call SaveBoolean(ObjectHashTable, 'A1AA', h, true)
        call SaveBoolean(ObjectHashTable, h, 'A1AA', true)
        set trig = null
    endfunction

    private function OnFindExistingSpiritFilter takes nothing returns boolean
        local unit spirit = GetFilterUnit()
        if GetUnitTypeId(spirit) == 'h07U' then
            if IssueImmediateOrderById(spirit, 851972) then
                call StartSpiritChannel(spirit, Temp__ArrayUnit[0], false)
            endif
            call SaveBoolean(ObjectHashTable, 99999, 99997, false)
        endif
        set spirit = null
        return false
    endfunction

    // 回音重踏前摇同步先祖之魂
    function EchoStompOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit tempSpirit = null
        if GetUnitTypeId(caster) == 'e00E' then
            set Temp__ArrayUnit[0] = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        elseif GetUnitTypeId(caster) == 'h07U' then
            set Temp__ArrayUnit[0] = LoadUnitHandle(ObjectHashTable, GetHandleId(caster), 'A1A8')
            if IssueImmediateOrderById(Temp__ArrayUnit[0], 852092) == false then
                call UnitAddAbility(caster, 'A2LK')
                call SetUnitAnimation(caster, "stand")
                call IssueImmediateOrderById(caster, 851972)
                call SaveBoolean(ObjectHashTable, GetHandleId(caster), 'A1AA', false)
                call SaveBoolean(ObjectHashTable, 'A1AA', GetHandleId(caster), false)
                set caster = null
                return
            endif
        else
            set Temp__ArrayUnit[0] = caster
        endif
        call SaveBoolean(ObjectHashTable, 99999, 99997, true)
        call GroupEnumUnitsOfPlayer(AK, GetOwningPlayer(caster), Condition(function OnFindExistingSpiritFilter))
        if LoadBoolean(ObjectHashTable, 99999, 99997) then
            set tempSpirit = CreateUnit(GetOwningPlayer(caster), 'h07U', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
            call UnitAddPermanentAbility(tempSpirit, 'Aloc')
            call UnitAddPermanentAbility(tempSpirit, 'Aetl')
            call SetUnitPosition(tempSpirit, GetUnitX(caster), GetUnitY(caster))
            call SetUnitScale(tempSpirit, 1.4, 1.4, 1.4)
            call IssueImmediateOrderById(tempSpirit, 851972)
            call StartSpiritChannel(tempSpirit, Temp__ArrayUnit[0], true)
            set tempSpirit = null
        endif
        set caster = null
    endfunction

endscope
