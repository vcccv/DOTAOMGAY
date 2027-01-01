scope Reincarnation

    //***************************************************************************
    //*
    //*  重生
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_REINCARNATION = GetHeroSKillIndexBySlot(HERO_INDEX_SKELETON_KING, 4)

        private constant integer HY_KEY_WRAITH_UNIT = 0
        private constant integer HY_KEY_WRAITH_PHASE = 0
        private constant integer HY_KEY_WRAITH_MANA = 10

        private constant integer HY_KEY_AURA_OWNER = 0
        private constant integer HY_KEY_AURA_GROUP = 1

        private constant integer HY_KEY_REVIVE_ABIL_ID = 1
        private constant integer HY_KEY_REVIVE_OWNER = 2
    endglobals

    private function IsBrewmasterElementFilter takes nothing returns boolean
        return IsUnitBrewmasterElementById(GetUnitTypeId(GetFilterUnit()))
    endfunction

    private function KillBrewmasterElements takes unit killer, unit victim returns nothing
        local group g = AllocationGroup(347)
        local unit first

        call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(victim), Condition(function IsBrewmasterElementFilter))
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call UnitRemoveAbility(first, 'Avul')
            if IsUnitType(first, UNIT_TYPE_SUMMONED) == false then
                call UnitRemoveBuffs(first, true, true)
            endif
            call UnitRemoveAbility(first, 'Aetl')
            call SetUnitInvulnerable(first, false)
            call UnitDamageTargetEx(killer, first, 1, 99999999)
            call UnitDamageTargetEx(killer, first, 2, 99999999)
            call UnitDamageTargetEx(killer, first, 3, 99999999)
            call UnitDamageTargetEx(killer, first, 7, 99999999)
            call UnitDamageTargetEx(killer, first, 10, 99999999)
            call GroupRemoveUnit(g, first)
        endloop

        call DeallocateGroup(g)
        set first = null
        set g = null
    endfunction

    private function OnWraithDeathOrTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit victim = GetTriggerUnit()
        local unit lastAttacker

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if GetUnitAbilityLevel(victim, 'A3DA') == 1 then
                call UnitRemoveAbility(victim, 'A3DA')
                call UnitRemoveAbility(victim, 'B3DA')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call ResetUnitVertexColor(victim)
                call BZR(victim)
            elseif GetUnitAbilityLevel(victim, 'A3D9') == 1 then
                // 如果有盾或者自杀就倒闭
                if LoadBoolean(HY, GetHandleId(victim), 'suic') or GetUnitAbilityLevel(victim, 'AIrc') == 1 then
                    call UnitRemoveAbility(victim, 'A3DK')
                    call UnitRemoveAbility(victim, 'B3I9')
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                else
                    // 正常死亡 0 / 0.1 / 4 秒计时器
                    call TriggerRegisterTimerEvent(trig, 0, false)
                    call TriggerRegisterTimerEvent(trig, .1, false)
                    call TriggerRegisterTimerEvent(trig, 4, false)
                    call SaveUnitHandle(HY, h, HY_KEY_WRAITH_UNIT, victim)
                    call SaveReal(HY, h, HY_KEY_WRAITH_MANA, GetUnitState(victim, UNIT_STATE_MANA))
                endif
            else
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
            call RemoveSavedHandle(HY, GetHandleId(victim), 'Leor')
        else
            // 计时器到期事件
            set victim = LoadUnitHandle(HY, h, HY_KEY_WRAITH_UNIT)
            if LoadInteger(HY, h, HY_KEY_WRAITH_PHASE) == 0 then
                // 0 秒进入冥魂形态
                call UnitRemoveAbility(victim, 'A3DK')
                call UnitRemoveAbility(victim, 'B3I9')
                call UnitAddPermanentAbility(victim, 'A3DA')
                call SaveInteger(HY, h, HY_KEY_WRAITH_PHASE, 1)
                call SetUnitVertexColor(victim, 140, 120, 100, 70)
                call DisableUnitBloodstone(victim)
                if LoadInteger(HY, GetHandleId(victim), 4333) == 1 then
                    call StartTimedUnitFlag(victim, 4334, 4.01)
                endif
                if LoadInteger(HY, GetHandleId(victim), 4418) == 1 then
                    call StartTimedUnitFlag(victim, 4419, 4.01)
                endif
            elseif LoadInteger(HY, h, HY_KEY_WRAITH_PHASE) == 1 then
                call SaveInteger(HY, h, HY_KEY_WRAITH_PHASE, 2)
                call SelectUnitAddForPlayer(victim, GetOwningPlayer(victim))
                call SetUnitState(victim, UNIT_STATE_MANA, LoadReal(HY, h, HY_KEY_WRAITH_MANA))
            else
                call UnitRemoveAbility(victim, 'A3DA')
                call UnitRemoveAbility(victim, 'B3DA')
                call ResetUnitVertexColor(victim)
                call UnitRemoveAbility(victim, 'Avul')
                call SetUnitInvulnerable(victim, false)
                if not IsUnitType(victim, UNIT_TYPE_SUMMONED) then
                    call UnitRemoveBuffs(victim, true, true)
                endif
                call UnitRemoveAbility(victim, 'Aetl')
                call SetWidgetLife(victim, 1)
                set lastAttacker = LoadUnitHandle(HY, GetHandleId(victim), 'lstd')
                if lastAttacker != null then
                    call UnitDamageTargetEx(lastAttacker, victim, 1, 99999999)
                    call UnitDamageTargetEx(lastAttacker, victim, 2, 99999999)
                    call UnitDamageTargetEx(lastAttacker, victim, 3, 99999999)
                    call UnitDamageTargetEx(lastAttacker, victim, 7, 99999999)
                    call UnitDamageTargetEx(lastAttacker, victim, 10, 99999999)
                    if UnitAlive(victim) then
                        if GetHandleId(lastAttacker) == 0 then
                            call KillUnit(victim)
                        else
                            if GetUnitAbilityLevel(victim, 'A0MQ') > 0 or GetUnitAbilityLevel(victim, 'A1B6') > 0 then
                                call KillBrewmasterElements(lastAttacker, victim)
                            endif
                        endif
                    endif
                else
                    call KillUnit(victim)
                endif
                call BZR(victim)
                if not UnitAlive(victim) then
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                else
                    call TriggerRegisterTimerEvent(trig, .02, true)
                endif
                set lastAttacker = null
            endif
        endif

        set trig = null
        set victim = null
        return false
    endfunction

    // 给友军英雄注册冥魂延命效果
    private function RegisterWraithTarget takes unit ally returns nothing
        local trigger trig
        local integer allyH = GetHandleId(ally)

        if not HaveSavedHandle(HY, allyH, 'Leor') and GetUnitAbilityLevel(ally, 'A3DA') == 0 then
            set trig = CreateTrigger()
            call SaveTriggerHandle(HY, allyH, 'Leor', trig)
            call TriggerRegisterDeathEvent(trig, ally)
            call TriggerAddCondition(trig, Condition(function OnWraithDeathOrTick))
            set trig = null
        endif
    endfunction

    // 冥魂光环 0.3 秒粘滞时间
    private function OnWraithAuraTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_AURA_OWNER)
        local group auraGroup = LoadGroupHandle(HY, h, HY_KEY_AURA_GROUP)
        local group enumGroup
        local unit first

        // 单位死亡且不在重生中，或失去 A 杖重生技能
        if (not UnitAlive(owner) and LoadInteger(HY, GetHandleId(owner), 'A1AZ') != 1) or GetUnitAbilityLevel(owner, 'A1AZ') == 0 then
            loop
                set first = FirstOfGroup(auraGroup)
                exitwhen first == null
                call UnitRemoveAbility(first, 'A3DK')
                call UnitRemoveAbility(first, 'B3I9')
                call GroupRemoveUnit(auraGroup, first)
            endloop
        else
            set TempUnit = owner
            set enumGroup = AllocationGroup(348)
            call GroupEnumUnitsInArea(enumGroup, GetUnitX(owner), GetUnitY(owner), 1200, null)

            loop
                set first = FirstOfGroup(auraGroup)
                exitwhen first == null
                if not IsUnitInGroup(first, enumGroup) then
                    call UnitRemoveAbility(first, 'A3DK')
                    call UnitRemoveAbility(first, 'B3I9')
                endif
                call GroupRemoveUnit(auraGroup, first)
            endloop

            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)
                // 友军存活非建筑非守卫英雄，且不处于冥魂形态
                if IsUnitAlly(TempUnit, GetOwningPlayer(first)) and IsAliveNotStrucNotWard(first) and IsUnitType(first, UNIT_TYPE_HERO) and GetUnitAbilityLevel(first, 'A3DA') == 0 then
                    call GroupAddUnit(auraGroup, first)
                    if GetUnitAbilityLevel(first, 'A3DK') == 0 then
                        call UnitAddPermanentAbility(first, 'A3DK')
                        call UnitMakeAbilityPermanent(first, true, 'A3D9')
                        call UnitMakeAbilityPermanent(first, true, 'A3I9')
                    endif
                    call RegisterWraithTarget(first)
                endif
            endloop
            call DeallocateGroup(enumGroup)
        endif

        set trig = null
        set owner = null
        set auraGroup = null
        set enumGroup = null
        set first = null
        return false
    endfunction

    private function StartWraithAura takes unit owner returns nothing
        local trigger trig
        local integer h
        local integer ownerH = GetHandleId(owner)

        if HaveSavedHandle(HY, ownerH, 'LeoR') == false then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveTriggerHandle(HY, ownerH, 'LeoR', trig)
            call TriggerRegisterTimerEvent(trig, .3, true)
            call SaveUnitHandle(HY, h, HY_KEY_AURA_OWNER, owner)
            call SaveGroupHandle(HY, h, HY_KEY_AURA_GROUP, AllocationGroup(349))
            call TriggerAddCondition(trig, Condition(function OnWraithAuraTick))
            set trig = null
        endif
        call SetAllPlayerAbilityUnavailable('A3DK')
    endfunction

    function ReincarnationOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call StartWraithAura(owner)
        set owner = null
    endfunction

    private function OnReviveTimer takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_REVIVE_OWNER)
        local integer abilId
        local integer level
        local real cd
        local integer baseCd
        local unit dummy

        if GetTriggerEvalCount(trig) == 1 then
            set abilId = LoadInteger(HY, h, HY_KEY_REVIVE_ABIL_ID)
            set level = GetUnitAbilityLevel(owner, abilId)
            set cd = YDWEGetUnitAbilityState(owner, abilId, 1)
            set baseCd = 280 - 60 * level
            if cd == baseCd or cd == (baseCd * 0.75) then
                set dummy = CreateUnit(GetOwningPlayer(owner), 'e00E', GetUnitX(owner), GetUnitY(owner), 0)
                call UnitAddAbility(dummy, 'A274')
                call IssueImmediateOrderById(dummy, 852096)
            endif
        else
            call SelectUnitForPlayerSingle(owner, GetOwningPlayer(owner))
            call KPX(owner)
            if GetUnitTypeId(owner) == 'N0MH' then
                call YDWEUnitTransform(owner, LoadInteger(ExtraHT, GetHandleId(owner), HTKEY_UNIT_ORIGIN_TYPEID))
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)

            set h = GetHandleId(owner)
            if LoadBoolean(ObjectHashTable, h, StringHash("morphedburn")) then
                call RAX(owner, LoadInteger(ObjectHashTable, h, StringHash("second")))
                call RAX(owner, LoadInteger(ObjectHashTable, h, StringHash("first")))
                call SaveBoolean(ObjectHashTable, h, StringHash("morphedburn"), false)
            endif
        endif

        set trig = null
        set owner = null
        set dummy = null
        return false
    endfunction

    private function OnHeroDeath takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_REVIVE_OWNER)
        local integer pid = GetPlayerId(GetOwningPlayer(owner))
        local boolean isReincarnation = false
        local integer abilId = 'A01Y'
        local integer level = GetUnitAbilityLevel(owner, abilId)
        local trigger reviveTrig
        local integer reviveH

        if level == 0 then
            set level = GetUnitAbilityLevel(owner, 'A1AZ')
            set abilId = 'A1AZ'
        endif

        if GetUnitAbilityCooldownRemaining(owner, abilId) == 0. and GetUnitState(owner, UNIT_STATE_MANA) >= GetUnitAbilityManaCost(owner, abilId) then
            if HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4]] == 'A01Y' or HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 6]] == 'A01Y' then
                set isReincarnation = true
            endif
        endif

        if isReincarnation then
            // 重生优先于冥魂延命
            if GetUnitAbilityLevel(owner, 'A3DK') != 0 then
                call UnitRemoveAbility(owner, 'A3DK')
            endif
            call StartTimedUnitFlag(owner, 'A1AZ', 3.)
            if IsTerrainPathable(GetUnitX(owner), GetUnitY(owner), PATHING_TYPE_WALKABILITY) then
                call Y_X(owner)
            endif
            set reviveTrig = CreateTrigger()
            set reviveH = GetHandleId(reviveTrig)
            call TriggerRegisterTimerEvent(reviveTrig, 0, false)
            call TriggerRegisterTimerEvent(reviveTrig, 3 + .01, false)
            call TriggerAddCondition(reviveTrig, Condition(function OnReviveTimer))
            call SaveUnitHandle(HY, reviveH, HY_KEY_REVIVE_OWNER, owner)
            call SaveInteger(HY, reviveH, HY_KEY_REVIVE_ABIL_ID, abilId)
            set reviveTrig = null
        endif

        set trig = null
        set owner = null
        return false
    endfunction

    function ReincarnationOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()

        call TriggerRegisterDeathEvent(trig, owner)
        call TriggerAddCondition(trig, Condition(function OnHeroDeath))
        call SaveUnitHandle(HY, h, HY_KEY_REVIVE_OWNER, owner)

        set trig = null
        set owner = null
    endfunction

endscope
