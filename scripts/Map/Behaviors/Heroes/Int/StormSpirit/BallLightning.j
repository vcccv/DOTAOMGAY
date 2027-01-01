scope BallLightning

    //***************************************************************************
    //*
    //*  球状闪电
    //*
    //***************************************************************************
    globals
        private integer ActiveTriggerHandle
        private integer ActiveLevel
        private unit ActiveCaster
        private real ActiveTraveledDistance

        private constant integer HY_KEY_STEP_DISTANCE = 0
        private constant integer HY_KEY_IS_SCEPTER = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_TAIL_FX = 32
        private constant integer HY_KEY_REMAINING_STEPS = 194
        private constant integer HY_KEY_VISUAL_UNIT = 195
        private constant integer HY_KEY_LIGHTNING = 196
        private constant integer HY_KEY_LIGHTNING_TAIL_X = 197
        private constant integer HY_KEY_LIGHTNING_TAIL_Y = 198
        private constant integer HY_KEY_TRAVELED_DISTANCE = 199
    endglobals

    function BallLightningOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real mana = GetUnitState(caster, UNIT_STATE_MANA)
        local real requiredMana

        if GetSpellAbilityId() == 'A3FJ' then
            set requiredMana = 15 + 0.05 * GetUnitState(caster, UNIT_STATE_MAX_MANA)
        else
            set requiredMana = 30 + 0.08 * GetUnitState(caster, UNIT_STATE_MAX_MANA)
        endif

        if mana < requiredMana then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0G8'))
        elseif IsUnitRooted(caster) then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0ZD'))
        endif

        set caster = null
    endfunction

    private function BallLightningDamageEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        if LoadBoolean(HY, ActiveTriggerHandle, GetHandleId(target)) == false then
            call SaveBoolean(HY, ActiveTriggerHandle, GetHandleId(target), true)
            call UnitDamageTargetEx(ActiveCaster, target, 1, ActiveTraveledDistance * (ActiveLevel * 4 + 4) / 100)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", target, "origin"))
        endif

        set target = null
    endfunction

    private function BallLightningOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit visualUnit = LoadUnitHandle(HY, h, HY_KEY_VISUAL_UNIT)
        local integer remainingSteps = LoadInteger(HY, h, HY_KEY_REMAINING_STEPS)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real cx = GetUnitX(caster)
        local real cy = GetUnitY(caster)
        local real angle = Atan2(ty - cy, tx - cx)
        local real stepDist = LoadReal(HY, h, HY_KEY_STEP_DISTANCE)
        local real nextX = cx + stepDist * Cos(angle)
        local real nextY = cy + stepDist * Sin(angle)
        local lightning bolt = LoadLightningHandle(HY, h, HY_KEY_LIGHTNING)
        local real lx = LoadReal(HY, h, HY_KEY_LIGHTNING_TAIL_X)
        local real ly = LoadReal(HY, h, HY_KEY_LIGHTNING_TAIL_Y)
        local real currentMana = GetUnitState(caster, UNIT_STATE_MANA)
        local real manaCost
        local group g = AllocationGroup(167)
        local real traveled = LoadReal(HY, h, HY_KEY_TRAVELED_DISTANCE)
        local boolean isScepter = LoadBoolean(HY, h, HY_KEY_IS_SCEPTER)

        if isScepter then
            set manaCost = stepDist * (10 + 0.006 * GetUnitState(caster, UNIT_STATE_MAX_MANA)) / 100
        else
            set manaCost = stepDist * (12 + 0.007 * GetUnitState(caster, UNIT_STATE_MAX_MANA)) / 100
        endif

        set traveled = traveled + stepDist
        call SaveReal(HY, h, HY_KEY_TRAVELED_DISTANCE, traveled * 1.)
        if GetTriggerEvalCount(t) > 25 then
            set lx = lx + stepDist * Cos(angle)
            set ly = ly + stepDist * Sin(angle)
            call SaveReal(HY, h, HY_KEY_LIGHTNING_TAIL_X, lx * 1.)
            call SaveReal(HY, h, HY_KEY_LIGHTNING_TAIL_Y, ly * 1.)
        endif

        call SetUnitState(caster, UNIT_STATE_MANA, RMaxBJ(currentMana - manaCost, 0))
        call MoveLightning(bolt, true, lx, ly, nextX, nextY)
        if IsUnitType(caster, UNIT_TYPE_HERO) then
            // 共享 OtherHashTable 键 99（位移标记）
            call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
        endif
        call SetUnitX(caster, nextX)
        call SetUnitY(caster, nextY)
        call SetUnitPosition(dummy, nextX, nextY)
        call SetUnitPosition(visualUnit, nextX, nextY)

        set TempUnit = caster
        set ActiveCaster = caster
        set ActiveTriggerHandle = h
        set ActiveLevel = level
        set ActiveTraveledDistance = traveled
        call GroupEnumUnitsInArea(g, nextX, nextY, 50 + 75 * level, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function BallLightningDamageEnumUnit)
        call DeallocateGroup(g)

        set remainingSteps = remainingSteps - 1
        call SaveInteger(HY, h, HY_KEY_REMAINING_STEPS, remainingSteps)
        call SetUnitVertexColorEx(caster, -1, -1, -1, 0)

        if remainingSteps == 0 or GetUnitState(caster, UNIT_STATE_MANA) < 1 then
            call DestroyLightning(bolt)
            call KillTreeByCircle(nextX, nextY, 75)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TAIL_FX))
            call RemoveUnit(dummy)
            call RemoveUnit(visualUnit)

            call UnitDecHideByColorCount(caster)
            call UnitDecNoPathingCount(caster)
            call UnitDecInvulnerableCount(caster)

            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call KillTreeByCircle(nextX, nextY, 75)
        endif

        set t = null
        set dummy = null
        set caster = null
        set bolt = null
        set g = null
        set visualUnit = null
        return false
    endfunction

    function BallLightningOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local unit dummy = null
        local unit visualUnit = null
        local real tx
        local real ty
        local trigger t = null
        local integer h
        local lightning bolt = null
        local integer level = GetUnitAbilityLevel(caster, 'A14O') + GetUnitAbilityLevel(caster, 'A3FJ')
        local real currentMana = GetUnitState(caster, UNIT_STATE_MANA)
        local real initialManaCost = 30 + 0.08 * GetUnitState(caster, UNIT_STATE_MAX_MANA)
        local boolean isScepter = false
        local real dist

        if GetUnitAbilityLevel(caster, 'A3FJ') > 0 then
            set initialManaCost = 15 + 0.05 * GetUnitState(caster, UNIT_STATE_MAX_MANA)
            set isScepter = true
        endif

        call SetUnitState(caster, UNIT_STATE_MANA, RMaxBJ(currentMana - initialManaCost, 0))
        if GetUnitState(caster, UNIT_STATE_MANA) > 10 then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            set dummy = CreateUnit(GetOwningPlayer(caster), 'o010', sx, sy, 0)
            set visualUnit = CreateUnit(GetOwningPlayer(caster), 'H07G', sx, sy, 0)
            set bolt = AddLightning("FORK", true, sx, sy, sx, sy)
            if GetSpellTargetUnit() == null then
                set tx = GetSpellTargetX()
                set ty = GetSpellTargetY()
            else
                set tx = GetUnitX(GetSpellTargetUnit())
                set ty = GetUnitY(GetSpellTargetUnit())
            endif
            set dist = GetDistanceBetween(tx, ty, sx, sy)
            if dist < 25 + 25 * level then
                call SaveReal(HY, h, HY_KEY_STEP_DISTANCE, dist)
            else
                call SaveReal(HY, h, HY_KEY_STEP_DISTANCE, 25 + 25 * level)
            endif

            call SetUnitVertexColor(visualUnit, 255, 255, 255, 0)

            call UnitIncHideByColorCount(caster)
            call UnitIncNoPathingCount(caster)
            call UnitIncInvulnerableCount(caster)

            call SetUnitPathing(dummy, false)
            call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_VISUAL_UNIT, visualUnit)
            call SaveLightningHandle(HY, h, HY_KEY_LIGHTNING, bolt)
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
            call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
            call SaveReal(HY, h, HY_KEY_LIGHTNING_TAIL_X, sx * 1.)
            call SaveReal(HY, h, HY_KEY_LIGHTNING_TAIL_Y, sy * 1.)
            call SaveReal(HY, h, HY_KEY_TRAVELED_DISTANCE, 0 * 1.)
            call SaveInteger(HY, h, HY_KEY_REMAINING_STEPS, IMaxBJ(R2I(SquareRoot((tx - sx) * (tx - sx) + (ty - sy) * (ty - sy)) / (25 + 25 * level)), 1))
            call SaveEffectHandle(HY, h, HY_KEY_TAIL_FX, AddSpecialEffectTarget("effects\\Lightning_Ball_Tail_FX.mdx", visualUnit, "origin"))
            call TriggerRegisterTimerEvent(t, 0.04, true)
            call TriggerAddCondition(t, Condition(function BallLightningOnTick))

            call UnitDodgeMissile(caster)
            call SaveBoolean(HY, h, HY_KEY_IS_SCEPTER, isScepter)
        endif

        set caster = null
        set dummy = null
        set visualUnit = null
        set t = null
        set bolt = null
    endfunction

endscope
