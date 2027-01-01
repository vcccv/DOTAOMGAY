scope Shackleshot

    //***************************************************************************
    //*
    //*  束缚击
    //*
    //***************************************************************************
    globals
        private destructable BestTreeTarget = null
        private unit BestUnitTarget = null
        private real BestAngleDiff = 0
        private constant real SHACKLE_MAX_ANGLE = 26
        private constant real SHACKLE_SEARCH_RANGE = 500
        private real CasterStartX
        private real CasterStartY

        private constant integer HY_KEY_IS_REFLECTED = 0
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_START_X = 6
        private constant integer HY_KEY_START_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_CASTER = 44
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_LIGHTNING = 196
        private constant integer HY_KEY_CAST_ANGLE = 248
        private constant integer HY_KEY_NOT_BLOCKED = 249
    endglobals

    private function FindBestTreeEnum takes nothing returns nothing
        local destructable tree = GetEnumDestructable()
        local real angle = Atan2(GetDestructableY(tree) - GetUnitY(TempUnit), GetDestructableX(tree) - GetUnitX(TempUnit))
        local real angleDiff = RAbsBJ((TempReal1 - angle) * bj_RADTODEG)

        if (IsTreeDestructable(tree) or GetDestructableTypeId(tree) == 'B005') and GetDestructableLife(tree) > 1 and angleDiff < BestAngleDiff and angleDiff < SHACKLE_MAX_ANGLE then
            set BestAngleDiff = angleDiff
            set BestTreeTarget = tree
        endif

        set tree = null
    endfunction

    private function FindShackleTree takes unit missile, unit target, real castAngle returns destructable
        local real x = GetUnitX(missile)
        local real y = GetUnitY(missile)
        local rect searchRect = Rect(x - SHACKLE_SEARCH_RANGE, y - SHACKLE_SEARCH_RANGE, x + SHACKLE_SEARCH_RANGE, y + SHACKLE_SEARCH_RANGE)

        set BestAngleDiff = 9999
        set TempUnit = missile
        set BestTreeTarget = null
        call EnumDestructablesInRect(searchRect, null, function FindBestTreeEnum)
        call RemoveRect(searchRect)

        set searchRect = null
        return BestTreeTarget
    endfunction

    private function FindBestUnitEnum takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        local real angle = Atan2(GetUnitY(candidate) - GetUnitY(TempUnit), GetUnitX(candidate) - GetUnitX(TempUnit))
        local real angleDiff = RAbsBJ((TempReal1 - angle) * bj_RADTODEG)

        if angleDiff < BestAngleDiff and angleDiff < SHACKLE_MAX_ANGLE and candidate != MissileHitTargetUnit then
            set BestAngleDiff = angleDiff
            set BestUnitTarget = candidate
        endif

        set candidate = null
    endfunction

    private function FindShackleUnit takes unit missile, unit target, real castAngle returns unit
        local group g = AllocationGroup(294)

        set BestUnitTarget = null
        set BestAngleDiff = 9999
        set TempUnit = missile
        set TempReal1 = Atan2(GetUnitY(target) - CasterStartY, GetUnitX(target) - CasterStartX)
        set MissileHitTargetUnit = target
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 600, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        call ForGroup(g, function FindBestUnitEnum)
        call DeallocateGroup(g)

        set g = null
        return BestUnitTarget
    endfunction

    private function ShackleshotOnLightningExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)

        if LoadLightningHandle(HY, h, HY_KEY_LIGHTNING) != null then
            call DestroyLightning(LoadLightningHandle(HY, h, HY_KEY_LIGHTNING))
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        return false
    endfunction

    private function ShackleshotMissileOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real castAngle = LoadReal(HY, h, HY_KEY_CAST_ANGLE)
        local real angle = Atan2(GetUnitY(target) - GetUnitY(missile), GetUnitX(target) - GetUnitX(missile))
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real x = GetUnitX(missile) + 50 * Cos(angle)
        local real y = GetUnitY(missile) + 50 * Sin(angle)
        local unit latchUnit
        local destructable latchTree
        local lightning bolt
        local unit dummy
        local boolean notBlocked = LoadBoolean(HY, h, HY_KEY_NOT_BLOCKED)
        local real stunDur1
        local real stunDur2
        local boolean isReflected
        local unit caster = null

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call KillUnit(missile)
        else
            call SetUnitX(missile, x)
            call SetUnitY(missile, y)
            call SetUnitFacing(missile, angle * bj_RADTODEG)
            if GetDistanceBetween(x, y, GetUnitX(target), GetUnitY(target)) < 45 then
                set CasterStartX = LoadReal(HY, h, HY_KEY_START_X)
                set CasterStartY = LoadReal(HY, h, HY_KEY_START_Y)
                set isReflected = LoadBoolean(HY, h, HY_KEY_IS_REFLECTED)
                set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                if GetUnitTypeId(target) != 'n00L' and notBlocked then
                    // 共享莲花球法术反弹（OtherHashTable2 'A3E9'）
                    if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false and isReflected == false then
                        call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                        call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                        call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
                        call ExecuteFunc("ShackleshotOnReflect")
                    endif
                    set latchUnit = FindShackleUnit(missile, target, castAngle)
                    set latchTree = FindShackleTree(missile, target, castAngle)
                    if latchUnit != null then
                        set t = CreateTrigger()
                        set h = GetHandleId(t)
                        set stunDur1 = CommonUnitAddStun(target, 0.75 * (level + 1), false)
                        set stunDur2 = CommonUnitAddStun(latchUnit, 0.75 * (level + 1), false)
                        call TriggerRegisterTimerEvent(t, RMaxBJ(stunDur1, stunDur2), false)
                        call TriggerAddCondition(t, Condition(function ShackleshotOnLightningExpire))
                        set bolt = AddLightning("MFPB", true, GetUnitX(target), GetUnitY(target), GetUnitX(latchUnit), GetUnitY(latchUnit))
                        call SetLightningColor(bolt, 0.5, 0.5, 1, 1)
                        call SaveLightningHandle(HY, h, HY_KEY_LIGHTNING, bolt)
                    elseif latchTree != null then
                        set t = CreateTrigger()
                        set h = GetHandleId(t)
                        set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
                        set stunDur1 = CommonUnitAddStun(target, 0.75 * (level + 1), false)
                        call TriggerRegisterTimerEvent(t, stunDur1, false)
                        call TriggerAddCondition(t, Condition(function ShackleshotOnLightningExpire))
                        set bolt = AddLightning("MFPB", true, GetUnitX(target), GetUnitY(target), GetDestructableX(latchTree), GetDestructableY(latchTree))
                        call SetLightningColor(bolt, 0.5, 0.5, 1, 1)
                        call SaveLightningHandle(HY, h, HY_KEY_LIGHTNING, bolt)
                        call SetDestructableAnimation(latchTree, "stand hit")
                    else
                        call CommonUnitAddStun(target, 0.75, false)
                    endif
                endif
                call KillUnit(missile)
            endif
        endif

        set t = null
        set missile = null
        set target = null
        set caster = null
        set bolt = null
        set latchUnit = null
        set latchTree = null
        set dummy = null
        return false
    endfunction

    private function LaunchShackleshot takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local real angle = Atan2(GetUnitY(target) - GetUnitY(caster), GetUnitX(target) - GetUnitX(caster))
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit missile = CreateUnit(GetOwningPlayer(caster), 'h077', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)
        local boolean notBlocked = UnitHasSpellShield(target) == false

        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_CAST_ANGLE, angle * 1.)
        call SaveBoolean(HY, h, HY_KEY_NOT_BLOCKED, notBlocked)
        call SaveReal(HY, h, HY_KEY_START_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, GetUnitY(caster) * 1.)
        call TriggerRegisterTimerEvent(t, 0.033, true)
        call TriggerAddCondition(t, Condition(function ShackleshotMissileOnTick))
        call TriggerRegisterDeathEvent(t, target)

        set missile = null
        set t = null
    endfunction

    function ShackleshotOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A12J')

        call LaunchShackleshot(caster, target, level, false)

        set caster = null
        set target = null
    endfunction

    function ShackleshotOnReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)

        call PlayLotusReflectEffect(caster)
        call LaunchShackleshot(caster, target, level, true)

        set caster = null
        set target = null
    endfunction

endscope
