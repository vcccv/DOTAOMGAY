scope TimberChain

    //***************************************************************************
    //*
    //*  伐木锯链
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_TIMBER_CHAIN = GetHeroSKillIndexBySlot(HERO_INDEX_GOBLIN_SHREDDER, 2)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_LEVEL_ALT = 5
        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_RETRACT_TRIG = 11
        private constant integer HY_KEY_MAX_STEPS = 12
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_HIT_GROUP = 16
        private constant integer HY_KEY_SEG_COUNT = 18
        private constant integer HY_KEY_CHAIN_BASE = 700
        private constant integer HY_KEY_LATCHED_TREE = 727
        private constant integer HY_KEY_INTERRUPTED = 740

        private integer enumLevel
        private integer treeCount
    endglobals

    private function DamageTarget takes unit caster, unit target returns nothing
        call UnitDamageTargetEx(caster, target, 3, 60 + 40 * enumLevel)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", target, "origin"))
    endfunction

    private function OnHitEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitInGroup(target, DK) == false then
            call GroupAddUnit(DK, target)
            call DamageTarget(TempUnit, target)
        endif
        set target = null
    endfunction

    private function OnRetractUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer segCount = LoadInteger(HY, h, HY_KEY_SEG_COUNT)
        local integer step = GetTriggerEvalCount(trig)
        local unit segment
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group g
        local boolean latchedTree = LoadBoolean(HY, h, HY_KEY_LATCHED_TREE)
        local boolean interrupted = LoadBoolean(HY, h, HY_KEY_INTERRUPTED)

        set enumLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
        if C5X(caster) then
            set interrupted = true
            call SaveBoolean(HY, h, HY_KEY_INTERRUPTED, interrupted)
        endif

        if latchedTree == false then
            set segment = LoadUnitHandle(HY, h, HY_KEY_CHAIN_BASE + segCount + 1 - step)
            call RemoveUnit(segment)
        else
            set segment = LoadUnitHandle(HY, h, HY_KEY_CHAIN_BASE + step)
            if interrupted == false then
                if IsUnitType(caster, UNIT_TYPE_HERO) then
                    call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
                endif
                call SetUnitX(caster, GetUnitX(segment))
                call SetUnitY(caster, GetUnitY(segment))
            endif
            call RemoveUnit(segment)
            set g = AllocationGroup(474)
            set TempUnit = caster
            set DK = hitGroup
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 250, Condition(function DMX))
            call ForGroup(g, function OnHitEnum)
            call DeallocateGroup(g)
        endif

        if step == segCount then
            call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 90)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set caster = null
        set segment = null
        set hitGroup = null
        set g = null
        return false
    endfunction

    private function CountTreesEnum takes nothing returns nothing
        local destructable tree = GetEnumDestructable()

        if IsTreeDestructable(tree) and IsDestructableDeadBJ(tree) == false then
            set treeCount = treeCount + 1
        endif
        set tree = null
    endfunction

    private function OnExtendUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer maxSteps = LoadInteger(HY, h, HY_KEY_MAX_STEPS)
        local integer step = GetTriggerEvalCount(trig)
        local real x = LoadReal(HY, h, HY_KEY_ORIGIN_X) + step * 50 * Cos(angle * bj_DEGTORAD)
        local real y = LoadReal(HY, h, HY_KEY_ORIGIN_Y) + step * 50 * Sin(angle * bj_DEGTORAD)
        local unit segment
        local trigger retractTrig = LoadTriggerHandle(HY, h, HY_KEY_RETRACT_TRIG)
        local integer retractH = GetHandleId(retractTrig)
        local integer segTypeId = 'u01Q'
        local rect searchRect
        local real halfSize = 90
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        set searchRect = Rect(x - halfSize, y - halfSize, x + halfSize, y + halfSize)
        set treeCount = 0
        call EnumDestructablesInRect(searchRect, null, function CountTreesEnum)
        call RemoveRect(searchRect)
        set searchRect = null

        if treeCount > 0 or step == maxSteps or step == (maxSteps - 1) or step == (maxSteps - 2) then
            set segTypeId = 'u01P'
        endif
        set segment = CreateUnit(GetOwningPlayer(caster), segTypeId, x, y, angle)
        call SaveUnitHandle(HY, retractH, HY_KEY_CHAIN_BASE + step, segment)

        if treeCount > 0 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call TriggerRegisterTimerEvent(retractTrig, .5 / maxSteps, true)
            call TriggerAddCondition(retractTrig, Condition(function OnRetractUpdate))
            call SaveInteger(HY, retractH, HY_KEY_SEG_COUNT, step)
            call SaveInteger(HY, retractH, HY_KEY_LEVEL, level)
            call SaveBoolean(HY, retractH, HY_KEY_LATCHED_TREE, true)
            call SaveUnitHandle(HY, retractH, HY_KEY_CASTER, caster)
            call SaveGroupHandle(HY, retractH, HY_KEY_HIT_GROUP, AllocationGroup(475))
            call SaveReal(HY, retractH, HY_KEY_ORIGIN_X, x * 1.)
            call SaveReal(HY, retractH, HY_KEY_ORIGIN_Y, y * 1.)
            call SaveBoolean(HY, retractH, HY_KEY_INTERRUPTED, false)
        elseif step > maxSteps then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call TriggerRegisterTimerEvent(retractTrig, .5 / maxSteps, true)
            call TriggerAddCondition(retractTrig, Condition(function OnRetractUpdate))
            call SaveInteger(HY, retractH, HY_KEY_SEG_COUNT, step)
            call SaveInteger(HY, retractH, HY_KEY_LEVEL, level)
            call SaveBoolean(HY, retractH, HY_KEY_LATCHED_TREE, false)
            call SaveUnitHandle(HY, retractH, HY_KEY_CASTER, caster)
            call SaveGroupHandle(HY, retractH, HY_KEY_HIT_GROUP, AllocationGroup(476))
            call SaveBoolean(HY, retractH, HY_KEY_INTERRUPTED, false)
        endif

        set trig = null
        set caster = null
        set segment = null
        set retractTrig = null
        return false
    endfunction

    function TimberChainOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetSpellTargetX(), GetSpellTargetY())
        local integer level = GetUnitAbilityLevel(caster, 'A2E3')
        local integer maxDist = 600 + 200 * level + R2I(GetUnitCastRangeBonus(caster))
        local integer maxSteps = maxDist / 50
        local trigger retractTrig = CreateTrigger()

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL_ALT, level)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_MAX_STEPS, maxSteps)
        call SaveTriggerHandle(HY, h, HY_KEY_RETRACT_TRIG, retractTrig)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, GetUnitY(caster) * 1.)
        call TriggerRegisterTimerEvent(trig, .5 / maxSteps, true)
        call TriggerAddCondition(trig, Condition(function OnExtendUpdate))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set trig = null
        set caster = null
        set retractTrig = null
    endfunction

endscope
