scope Chakram

    //***************************************************************************
    //*
    //*  锯齿飞轮
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_CHAKRAM = GetHeroSKillIndexBySlot(HERO_INDEX_GOBLIN_SHREDDER, 4)
        constant integer CHAKRAM_ABILITY_ID = 'A2E5'
        constant integer CHAKRAM_UPGRADED_ABILITY_ID = 'A43S'
        constant integer CHAKRAM_RETURN_ABILITY_ID = 'A2FX'

        constant integer SECOND_CHAKRAM_ABILITY_ID = 'A43Q'
        constant integer SECOND_CHAKRAM_RETURN_ABILITY_ID = 'A43P'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ABIL_ID = 2
        private constant integer HY_KEY_RETURN_ABIL_ID = 4
        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7
        private constant integer HY_KEY_STATE = 33
        private constant integer HY_KEY_TICK_COUNT = 34
        private constant integer HY_KEY_SAW_DUMMY = 45
        private constant integer HY_KEY_HIT_GROUP = 187

        private group enumHitGroup
        private unit enumCaster
        private integer enumLevel
    endglobals

    function ChakramOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        if not UnitAddPermanentAbility(owner, SECOND_CHAKRAM_ABILITY_ID) then
            call UnitEnableAbility(owner, SECOND_CHAKRAM_ABILITY_ID, true)
        endif
        call SetUnitAbilityLevel(owner, SECOND_CHAKRAM_ABILITY_ID, GetUnitAbilityLevel(owner, CHAKRAM_ABILITY_ID))
        set owner = null
    endfunction

    function ChakramOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitDisableAbility(owner, SECOND_CHAKRAM_ABILITY_ID, true)
        set owner = null
    endfunction

    function ChakramOnRemoveScepterLegacy takes nothing returns nothing
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(TempUnit), 'A43Q', false)
        call SaveBoolean(ObjectHashTable, GetHandleId(TempUnit), 'A43Q', false)
    endfunction

    private function GetSlowDummy takes unit target returns unit
        local unit dummy

        if HaveSavedHandle(OtherHashTable2, 'A3GA', 0) and GetUnitState(LoadUnitHandle(OtherHashTable2, 'A3GA', 0), UNIT_STATE_LIFE) > .5 then
            set dummy = LoadUnitHandle(OtherHashTable2, 'A3GA', 0)
            call SetUnitX(dummy, GetUnitX(target))
            call SetUnitY(dummy, GetUnitY(target))
            call SetUnitOwner(dummy, GetOwningPlayer(target), false)
        else
            set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call SaveUnitHandle(OtherHashTable2, 'A3GA', 0, dummy)
        endif
        set TempUnit = dummy
        set dummy = null
        return TempUnit
    endfunction

    private function ApplySlow takes unit target returns nothing
        local unit dummy = GetSlowDummy(target)
        local integer hpPct = R2I(100 * GetWidgetLife(target) / GetUnitState(target, UNIT_STATE_MAX_LIFE))
        local integer slowTier = IMaxBJ(IMinBJ(R2I(100 - hpPct) / 5, 20), 1)

        call UnitAddAbility(dummy, 'A3GA' - 1 + slowTier)
        call IssueTargetOrderById(dummy, 852075, target)
        call UnitRemoveAbility(dummy, 'A3GA' - 1 + slowTier)
        set dummy = null
    endfunction

    private function OnStayDamageEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsGameEnd == false then
            call UnitDamageTargetEx(enumCaster, target, 3, (25 + 25 * enumLevel) * .5)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", target, "origin"))
            call ApplySlow(target)
        endif
        set target = null
    endfunction

    private function OnPassDamageEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitInGroup(target, enumHitGroup) == false then
            call GroupAddUnit(enumHitGroup, target)
            call UnitDamageTargetEx(enumCaster, target, 3, 60 + 40 * enumLevel)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", target, "origin"))
            call ApplySlow(target)
        endif
        set target = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit sawDummy = LoadUnitHandle(HY, h, HY_KEY_SAW_DUMMY)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real x
        local real y
        local real angle
        local integer state = LoadInteger(HY, h, HY_KEY_STATE)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group g
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT)
        local real manaCost
        local integer abilId = LoadInteger(HY, h, HY_KEY_ABIL_ID)
        local integer returnAbilId = LoadInteger(HY, h, HY_KEY_RETURN_ABIL_ID)

        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == returnAbilId then
                // 收回锯齿飞轮
                call SaveInteger(HY, h, HY_KEY_STATE, 2)
                call GroupClear(hitGroup)
                call ToggleSkill.SetState(caster, abilId, false)
                call UnitRemoveBEimAbility(caster)
            endif
        elseif GetTriggerEventId() == EVENT_WIDGET_DEATH then
            // 单位死亡，锯齿飞轮消失
            if state != 2 then
                call ToggleSkill.SetState(caster, abilId, false)
            endif
            call UnitEnableAbility(caster, ToggleSkill.GetUnitVaildDefaultId(caster, abilId), false)
            call UnitDecDisableAttackCount(caster)
            call UnitRemoveBEimAbility(caster)
            call UnitRemoveAbility(caster, 'BNms')
            call KillUnit(sawDummy)

            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif state == 0 then
            // 前进
            set angle = AngleBetweenXY(GetUnitX(sawDummy), GetUnitY(sawDummy), tx, ty) * bj_DEGTORAD
            set x = GetUnitX(sawDummy) + 18 * Cos(angle)
            set y = GetUnitY(sawDummy) + 18 * Sin(angle)
            call KillTreeByCircle(x, y, 175)
            if GetDistanceBetween(x, y, tx, ty) < 40 then
                set x = tx
                set y = ty
            endif
            call SetUnitX(sawDummy, x)
            call SetUnitY(sawDummy, y)

            set TempUnit = caster
            set enumCaster = caster
            set enumLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
            set enumHitGroup = hitGroup
            set g = AllocationGroup(477)
            call GroupEnumUnitsInArea(g, x, y, 200, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnPassDamageEnum)
            call DeallocateGroup(g)

            if x == tx and y == ty then
                call SaveInteger(HY, h, HY_KEY_STATE, 1)
                call GroupClear(hitGroup)
            endif
        elseif state == 1 then
            // 停留旋转
            set tickCount = tickCount + 1
            if tickCount == 25 then
                set x = GetUnitX(sawDummy)
                set y = GetUnitY(sawDummy)
                call KillTreeByCircle(x, y, 175)
                set tickCount = 0
                set TempUnit = caster
                set enumCaster = caster
                set enumLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
                set g = AllocationGroup(478)
                call GroupEnumUnitsInArea(g, x, y, 200, Condition(function FilterLivingEnemyNonStructureNonWard))
                call ForGroup(g, function OnStayDamageEnum)
                call DeallocateGroup(g)

                set manaCost = (15 + 5 * enumLevel) / 2
                if GetUnitState(caster, UNIT_STATE_MANA) < manaCost or GetUnitDistanceEx(caster, sawDummy) > 2000 then
                    // 蓝量不足或超出最大距离，自动收回
                    call SaveInteger(HY, h, HY_KEY_STATE, 2)
                    call GroupClear(hitGroup)
                    call ToggleSkill.SetState(caster, abilId, false)
                    call UnitRemoveBEimAbility(caster)
                    call UnitRemoveAbility(caster, 'BNms')
                else
                    call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) - manaCost)
                endif
            endif
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
        elseif state == 2 then
            // 收回
            set angle = AngleBetweenXY(GetUnitX(sawDummy), GetUnitY(sawDummy), GetUnitX(caster), GetUnitY(caster)) * bj_DEGTORAD
            set x = GetUnitX(sawDummy) + 16 * Cos(angle)
            set y = GetUnitY(sawDummy) + 16 * Sin(angle)
            call KillTreeByCircle(x, y, 175)
            call SetUnitX(sawDummy, x)
            call SetUnitY(sawDummy, y)

            set TempUnit = caster
            set enumCaster = caster
            set enumLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
            set enumHitGroup = hitGroup
            set g = AllocationGroup(479)
            call GroupEnumUnitsInArea(g, x, y, 200, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnPassDamageEnum)
            call DeallocateGroup(g)

            if GetDistanceBetween(x, y, GetUnitX(caster), GetUnitY(caster)) < 40 then
                call KillUnit(sawDummy)
                call DeallocateGroup(hitGroup)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)

                call UnitEnableAbility(caster, ToggleSkill.GetUnitVaildDefaultId(caster, abilId), false)
                call UnitDecDisableAttackCount(caster)
            endif
        endif

        set trig = null
        set caster = null
        set sawDummy = null
        set hitGroup = null
        set g = null
        return false
    endfunction

    function ChakramOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), tx, ty) * bj_DEGTORAD
        local unit sawDummy = CreateUnit(GetOwningPlayer(caster), 'h0DS', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer returnAbilId
        local integer abilId = GetSpellAbilityId()

        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnUpdate))

        call SaveUnitHandle(HY, h, HY_KEY_SAW_DUMMY, sawDummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call SaveInteger(HY, h, HY_KEY_STATE, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, abilId))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(480))
        call SaveInteger(HY, h, HY_KEY_ABIL_ID, abilId)

        if abilId == CHAKRAM_ABILITY_ID or abilId == CHAKRAM_UPGRADED_ABILITY_ID then
            set returnAbilId = CHAKRAM_RETURN_ABILITY_ID
        else
            set returnAbilId = SECOND_CHAKRAM_RETURN_ABILITY_ID
        endif
        call ToggleSkill.SetState(caster, abilId, true)
        call UnitIncDisableAttackCount(caster)
        call UnitDisableAbility(caster, abilId, false)
        call SaveInteger(HY, h, HY_KEY_RETURN_ABIL_ID, returnAbilId)

        set caster = null
        set trig = null
        set sawDummy = null
    endfunction

    function ChakramOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()

        if GetUnitAbilityLevel(owner, 'A43Q') > 0 then
            call SetUnitAbilityLevel(owner, 'A43Q', GetUnitAbilityLevel(owner, 'A2E5') + GetUnitAbilityLevel(owner, 'A43S'))
        endif
        set owner = null
    endfunction

endscope
