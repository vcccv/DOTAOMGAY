scope WhirlingAxes

    globals
        constant integer SKILL_INDEX_WHIRLING_AXES = GetHeroSKillIndexBySlot(HERO_INDEX_TROLL_WARLORD, 2)
        constant integer WHIRLING_AXES_MELEE_ABILITY_ID = 'A21N'
        constant integer WHIRLING_AXES_RANGED_ABILITY_ID = 'A21M'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_OWNER_PLAYER = 54
        private constant integer HY_KEY_HIT_GROUP = 187
        private constant integer HY_KEY_RANGED_AXE_BASE = 393
        private constant integer HY_KEY_DISTANCE = 433
        private constant integer HY_KEY_MELEE_AXE_1 = 675
        private constant integer HY_KEY_MELEE_AXE_2 = 676

        private unit s_caster = null
        private unit s_dummy = null
        private group s_hitGroup = null
        private integer s_level = 0
    endglobals

    private function OnSyncLevel takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = GetUnitAbilityLevel(owner, 'A21L')
        if level == 0 then
            set level = GetUnitAbilityLevel(owner, WHIRLING_AXES_RANGED_ABILITY_ID)
        endif
        call SetUnitAbilityLevel(owner, WHIRLING_AXES_MELEE_ABILITY_ID, level)
        call SetUnitAbilityLevel(owner, WHIRLING_AXES_RANGED_ABILITY_ID, level)
        set trig = null
        set owner = null
        return false
    endfunction

    function WhirlingAxesOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        call UnitAddPermanentAbility(owner, WHIRLING_AXES_MELEE_ABILITY_ID)
        call UnitAddPermanentAbility(owner, WHIRLING_AXES_RANGED_ABILITY_ID)
        // 4416/4417 为巨魔近远程技能切换共享状态键
        call SaveInteger(HY, GetHandleId(owner), 4416, 2)
        call SaveInteger(HY, GetHandleId(owner), 4417, 2)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnSyncLevel))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, owner)
        call SavePlayerHandle(HY, h, HY_KEY_OWNER_PLAYER, GetOwningPlayer(owner))
        set trig = null
        set owner = null
    endfunction

    //***************************************************************************
    //*
    //*  旋风飞斧 - 远程
    //*
    //***************************************************************************
    private function HitRangedTarget takes unit caster, unit target, unit dummy, integer level returns nothing
        call SetUnitOwner(dummy, GetOwningPlayer(target), false)
        call SetUnitAbilityLevel(dummy, 'A21P', level)
        call IssueTargetOrderById(dummy, 852075, target)
        call UnitDamageTargetEx(caster, target, 1, 75)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", target, "overhead"))
    endfunction

    private function OnEnumRangedTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        if IsUnitInGroup(target, s_hitGroup) == false then
            call GroupAddUnit(s_hitGroup, target)
            call HitRangedTarget(s_caster, target, s_dummy, s_level)
        endif
        set target = null
    endfunction

    private function OnRangedUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real originX = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real originY = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local real x
        local real y
        local unit axe0 = LoadUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE)
        local unit axe1 = LoadUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 1)
        local unit axe2 = LoadUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 2)
        local unit axe3 = LoadUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 3)
        local unit axe4 = LoadUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 4)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE) - 12.5
        local real dist = LoadReal(HY, h, HY_KEY_DISTANCE) + 900 / 20.
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit axe
        local group enumGroup
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer i = 0
        call SaveReal(HY, h, HY_KEY_DISTANCE, dist * 1.)
        set s_caster = caster
        set s_dummy = dummy
        set s_hitGroup = hitGroup
        set s_level = level
        set enumGroup = AllocationGroup(290)
        loop
            exitwhen HaveSavedHandle(HY, h, HY_KEY_RANGED_AXE_BASE + i) == false
            set axe = LoadUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + i)
            if axe != null and UnitAlive(axe) then
                call SetUnitX(axe, CoordinateX50(originX + dist * Cos(angle * bj_DEGTORAD)))
                call SetUnitY(axe, CoordinateY50(originY + dist * Sin(angle * bj_DEGTORAD)))
                set x = GetUnitX(axe)
                set y = GetUnitY(axe)
                set TempUnit = caster
                call GroupEnumUnitsInArea(enumGroup, x, y, 125, Condition(function FilterLivingEnemyNotMagicImmune))
                call ForGroup(enumGroup, function OnEnumRangedTarget)
                call GroupClear(enumGroup)
            endif
            set angle = angle + 6.25
            set i = i + 1
        endloop
        call DeallocateGroup(enumGroup)
        if GetTriggerEvalCount(trig) > 20 then
            call KillUnit(axe0)
            call KillUnit(axe1)
            call KillUnit(axe2)
            call KillUnit(axe3)
            call KillUnit(axe4)
            call KillUnit(dummy)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set axe0 = null
        set axe1 = null
        set axe2 = null
        set axe3 = null
        set axe4 = null
        set dummy = null
        set axe = null
        set hitGroup = null
        set enumGroup = null
        return false
    endfunction

    function WhirlingAxesRangedOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x0 = GetUnitX(caster)
        local real y0 = GetUnitY(caster)
        local real x1 = GetSpellTargetX()
        local real y1 = GetSpellTargetY()
        local real angle = AngleBetweenXY(x0, y0, x1, y1)
        local player casterPlayer = GetOwningPlayer(caster)
        local unit axe0 = CreateUnit(casterPlayer, 'e02Z', x0, y0, angle - 12.5)
        local unit axe1 = CreateUnit(casterPlayer, 'e02Z', x0, y0, angle - 6.25)
        local unit axe2 = CreateUnit(casterPlayer, 'e02Z', x0, y0, angle)
        local unit axe3 = CreateUnit(casterPlayer, 'e02Z', x0, y0, angle + 6.25)
        local unit axe4 = CreateUnit(casterPlayer, 'e02Z', x0, y0, angle + 12.5)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = CreateUnit(casterPlayer, 'e00E', x0, y0, 0)
        call UnitAddAbility(dummy, 'A21P')
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE, axe0)
        call SaveUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 1, axe1)
        call SaveUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 2, axe2)
        call SaveUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 3, axe3)
        call SaveUnitHandle(HY, h, HY_KEY_RANGED_AXE_BASE + 4, axe4)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, x0 * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, y0 * 1.)
        call SaveReal(HY, h, HY_KEY_DISTANCE, 0 * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(291))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, WHIRLING_AXES_RANGED_ABILITY_ID))
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnRangedUpdate))
        set caster = null
        set casterPlayer = null
        set axe0 = null
        set axe1 = null
        set axe2 = null
        set axe3 = null
        set axe4 = null
        set trig = null
        set dummy = null
    endfunction

    //***************************************************************************
    //*
    //*  旋风飞斧 - 近战
    //*
    //***************************************************************************
    private function HitMeleeTarget takes unit caster, unit target, unit dummy, integer level returns nothing
        call SetUnitOwner(dummy, GetOwningPlayer(target), false)
        call SetUnitAbilityLevel(dummy, 'A21O', level)
        call IssueTargetOrderById(dummy, 852190, target)
        call UnitDamageTargetEx(caster, target, 1, 25 + 50 * level)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", target, "overhead"))
    endfunction

    private function OnEnumMeleeTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        if IsUnitInGroup(target, s_hitGroup) == false then
            call GroupAddUnit(s_hitGroup, target)
            call HitMeleeTarget(s_caster, target, s_dummy, s_level)
        endif
        set target = null
    endfunction

    private function OnMeleeUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit axe1 = LoadUnitHandle(HY, h, HY_KEY_MELEE_AXE_1)
        local unit axe2 = LoadUnitHandle(HY, h, HY_KEY_MELEE_AXE_2)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real dist = LoadReal(HY, h, HY_KEY_DISTANCE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group enumGroup = AllocationGroup(288)
        if GetTriggerEvalCount(trig) <= 50 then
            set angle = angle + 20
            set dist = dist + 7
            call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
            call SaveReal(HY, h, HY_KEY_DISTANCE, dist * 1.)
        elseif GetTriggerEvalCount(trig) <= 100 then
            set angle = angle + 20
            set dist = dist - 7
            call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
            call SaveReal(HY, h, HY_KEY_DISTANCE, dist * 1.)
        endif
        call SetUnitX(axe1, CoordinateX50(x + dist * Cos(angle * bj_DEGTORAD)))
        call SetUnitY(axe1, CoordinateY50(y + dist * Sin(angle * bj_DEGTORAD)))
        set angle = angle + 180
        call SetUnitX(axe2, CoordinateX50(x + dist * Cos(angle * bj_DEGTORAD)))
        call SetUnitY(axe2, CoordinateY50(y + dist * Sin(angle * bj_DEGTORAD)))
        set TempUnit = caster
        set s_caster = caster
        set s_dummy = dummy
        set s_hitGroup = hitGroup
        set s_level = level
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(axe1), GetUnitY(axe1), 125, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(enumGroup, function OnEnumMeleeTarget)
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(axe2), GetUnitY(axe2), 125, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(enumGroup, function OnEnumMeleeTarget)
        call DeallocateGroup(enumGroup)
        if GetTriggerEvalCount(trig) > 100 then
            call KillUnit(axe1)
            call KillUnit(axe2)
            call KillUnit(dummy)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set axe1 = null
        set axe2 = null
        set dummy = null
        set hitGroup = null
        set enumGroup = null
        return false
    endfunction

    function WhirlingAxesMeleeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local player casterPlayer = GetOwningPlayer(caster)
        local unit axe1 = CreateUnit(casterPlayer, 'e02Y', x, y, 0)
        local unit axe2 = CreateUnit(casterPlayer, 'e02Y', x, y, 0)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = CreateUnit(casterPlayer, 'e00E', x, y, 0)
        call UnitAddAbility(dummy, 'A21O')
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_MELEE_AXE_1, axe1)
        call SaveUnitHandle(HY, h, HY_KEY_MELEE_AXE_2, axe2)
        call SaveReal(HY, h, HY_KEY_ANGLE, 0 * 1.)
        call SaveReal(HY, h, HY_KEY_DISTANCE, 0 * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, WHIRLING_AXES_MELEE_ABILITY_ID))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(289))
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnMeleeUpdate))
        call EnableAttackEffectByTime(16, 12.)
        set caster = null
        set casterPlayer = null
        set axe1 = null
        set axe2 = null
        set trig = null
        set dummy = null
    endfunction

endscope
