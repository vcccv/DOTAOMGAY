scope Tether

    //***************************************************************************
    //*
    //*  闪电之链
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_TETHER = GetHeroSKillIndexBySlot(HERO_INDEX_GUARDIAN_WISP, 1)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_PULL_FX = 32
        private constant integer HY_KEY_SLOWED_GROUP = 133
        private constant integer HY_KEY_LINK_FX = 196
        private constant integer HY_KEY_PREV_MANA_PCT = 667
        private constant integer HY_KEY_PREV_HP_PCT = 670

        private group enumSlowedGroup
        private integer enumLevel
    endglobals

    private function SlowEnemyEnum takes nothing returns nothing
        local unit enemy = GetEnumUnit()

        if IsUnitInGroup(enemy, enumSlowedGroup) == false then
            call GroupAddUnit(enumSlowedGroup, enemy)
            call UnitAddAbilityToTimed(enemy, 'A304', 1, .25 + .5 * enumLevel, 'B304')
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\DragonHawkMissile\\DragonHawkMissile.mdl", enemy, "chest"))
        endif
        set enemy = null
    endfunction

    private function CheckLineSlow takes unit caster, unit target, group slowedGroup, integer level returns nothing
        local real x1 = GetUnitX(caster)
        local real y1 = GetUnitY(caster)
        local real x2 = GetUnitX(target)
        local real y2 = GetUnitY(target)
        local real angle = AngleBetweenXY(x1, y1, x2, y2) * bj_DEGTORAD
        local real x
        local real y
        local real dist = GetDistanceBetween(x1, y1, x2, y2)
        local group g = AllocationGroup(448)
        local integer i = 1

        set enumSlowedGroup = slowedGroup
        set enumLevel = level
        loop
            exitwhen i > 8
            set TempUnit = caster
            set x = x1 + dist * i / 8 * Cos(angle)
            set y = y1 + dist * i / 8 * Sin(angle)
            call GroupEnumUnitsInArea(g, x, y, 100, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function SlowEnemyEnum)
            call GroupClear(g)
            set i = i + 1
        endloop

        call DeallocateGroup(g)
        set g = null
    endfunction

    private function IsRelocating takes unit caster returns boolean
        // 共享降临进行中标记 4294
        return LoadInteger(HY, GetHandleId(caster), 4294) == 1
    endfunction

    private function OnPullUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real dist = GetUnitDistanceEx(caster, target)
        local real angle = AngleBetweenUnit(caster, target) * bj_DEGTORAD
        local real x = GetUnitX(caster) + 20 * Cos(angle)
        local real y = GetUnitY(caster) + 20 * Sin(angle)
        local location fixedLoc

        if dist < 300 or dist > 2150 then
            set fixedLoc = GetTerrainCliffFixLocation(x, y)
            set x = GetLocationX(fixedLoc)
            set y = GetLocationY(fixedLoc)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, CoordinateX50(x))
            call SetUnitY(caster, CoordinateY50(y))
            call KillTreeByCircle(x, y, 350)
            call RemoveLocation(fixedLoc)
            set fixedLoc = null
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_PULL_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            // 共享拉近中标记 4295
            call SaveInteger(HY, GetHandleId(caster), 4295, 2)
        else
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, x)
            call SetUnitY(caster, y)
        endif

        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnTetherUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local group slowedGroup = LoadGroupHandle(HY, h, HY_KEY_SLOWED_GROUP)
        local lightning link = LoadLightningHandle(HY, h, HY_KEY_LINK_FX)
        local integer tick = GetTriggerEvalCount(trig)
        local real dist = GetUnitDistanceEx(caster, target)
        local real alpha = 1
        local real curHp = GetWidgetLife(caster)
        local real curMana = GetUnitState(caster, UNIT_STATE_MANA)
        local real prevHpPct = LoadReal(HY, h, HY_KEY_PREV_HP_PCT)
        local real prevManaPct = LoadReal(HY, h, HY_KEY_PREV_MANA_PCT)
        local real curHpPct
        local real curManaPct

        if target == null or caster == null or IsUnitDeath(caster) or (tick > 600 and IsRelocating(caster) == false and (LoadInteger(HY, GetHandleId(caster), 4295) == 1) == false) or (dist > 925 and LoadInteger(HY, GetHandleId(caster), 4295) != 1) or GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A1TU') then
            call DeallocateGroup(slowedGroup)
            call DestroyLightning(link)
            call UnitRemoveAbility(target, 'A1TM')
            call UnitRemoveAbility(target, 'A1TL')
            call UnitRemoveAbility(target, 'A1TK')
            call UnitRemoveAbility(target, 'A1TN')
            call UnitRemoveAbility(target, 'B0DH')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)

            call UnitRemoveAbility(caster, 'A1TM')
            call UnitRemoveAbility(caster, 'A1TL')
            call UnitRemoveAbility(caster, 'A1TK')
            call UnitRemoveAbility(caster, 'A1TN')
            call UnitRemoveAbility(caster, 'B0DH')
            call UnitRemoveAbility(caster, 'A1TU')
            if Rubick_AbilityFilter(caster, 'A1TA') then
                call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A1TA', true)
            endif
            // 清除共享连线目标 652
            call RemoveSavedHandle(HY, GetHandleId(caster), 652)
        else
            set curHpPct = curHp / GetUnitState(caster, UNIT_STATE_MAX_LIFE)
            set curManaPct = curMana / GetUnitState(caster, UNIT_STATE_MAX_MANA)
            if curHpPct - prevHpPct > 0 and (curHpPct - prevHpPct) < .5 then
                // 共享禁疗标记 4298（冰晶爆轰）
                if (LoadInteger(HY, GetHandleId(caster), 4298) == 1) == false then
                    call SetWidgetLife(target, GetWidgetLife(target) + (curHpPct - prevHpPct) * GetUnitState(caster, UNIT_STATE_MAX_LIFE) * 1.5)
                endif
            endif
            if curManaPct - prevManaPct > 0 and (curManaPct - prevManaPct) < .5 then
                call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) + (curManaPct - prevManaPct) * GetUnitState(caster, UNIT_STATE_MAX_MANA) * 1.5)
            endif

            call SaveReal(HY, h, HY_KEY_PREV_HP_PCT, GetWidgetLife(caster) / GetUnitState(caster, UNIT_STATE_MAX_LIFE) * 1.)
            call SaveReal(HY, h, HY_KEY_PREV_MANA_PCT, GetUnitState(caster, UNIT_STATE_MANA) / GetUnitState(caster, UNIT_STATE_MAX_MANA) * 1.)
            call MoveLightning(link, true, GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target))
            call CheckLineSlow(caster, target, slowedGroup, LoadInteger(HY, h, HY_KEY_LEVEL))

            if IsUnitVisibleToPlayer(caster, LocalPlayer) == false and IsUnitVisibleToPlayer(target, LocalPlayer) == false then
                set alpha = 0
            endif
            if IsPlayerObserverEx(LocalPlayer) then
                set alpha = 1
            endif
            if dist < 700 or LoadInteger(HY, GetHandleId(caster), 4295) == 1 then
                call SetLightningColor(link, .0, 1., 1., alpha)
            else
                call SetLightningColor(link, .8, .7, .4, alpha)
            endif
        endif

        set trig = null
        set caster = null
        set target = null
        set slowedGroup = null
        set link = null
        return false
    endfunction

    function TetherOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local lightning link = AddLightning("CHIM", true, GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target))
        local integer level = GetUnitAbilityLevel(caster, 'A1TA')
        local integer speedAbilId
        local real dist = GetUnitDistanceEx(caster, target)
        local trigger pullTrig
        local integer pullH

        call SetLightningColor(link, .0, 1., 1., 1)
        call UnitAddPermanentAbility(caster, 'A1TU')
        if level == 1 then
            set speedAbilId = 'A1TM'
        elseif level == 2 then
            set speedAbilId = 'A1TL'
        elseif level == 3 then
            set speedAbilId = 'A1TK'
        elseif level == 4 then
            set speedAbilId = 'A1TN'
        endif

        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A1TA', false)
        call UnitAddPermanentAbility(caster, speedAbilId)
        call UnitAddPermanentAbility(target, speedAbilId)

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveGroupHandle(HY, h, HY_KEY_SLOWED_GROUP, AllocationGroup(449))
        call SaveLightningHandle(HY, h, HY_KEY_LINK_FX, link)
        call SaveReal(HY, h, HY_KEY_PREV_HP_PCT, GetWidgetLife(caster) / GetUnitState(caster, UNIT_STATE_MAX_LIFE) * 1.)
        call SaveReal(HY, h, HY_KEY_PREV_MANA_PCT, GetUnitState(caster, UNIT_STATE_MANA) / GetUnitState(caster, UNIT_STATE_MAX_MANA) * 1.)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnTetherUpdate))

        // 共享连线目标 652（供过载与降临读取）
        call SaveUnitHandle(HY, GetHandleId(caster), 652, target)

        if dist > 700 then
            set pullTrig = CreateTrigger()
            set pullH = GetHandleId(pullTrig)
            call SaveUnitHandle(HY, pullH, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, pullH, HY_KEY_TARGET, target)
            call SaveEffectHandle(HY, pullH, HY_KEY_PULL_FX, AddSpecialEffectTarget("Abilities\\Weapons\\DragonHawkMissile\\DragonHawkMissile.mdl", caster, "chest"))
            call TriggerRegisterTimerEvent(pullTrig, .02, true)
            call TriggerAddCondition(pullTrig, Condition(function OnPullUpdate))
            // 共享拉近中标记 4295
            call SaveInteger(HY, GetHandleId(caster), 4295, 1)
            set pullTrig = null
        endif

        set caster = null
        set target = null
        set link = null
        set trig = null
    endfunction

endscope
