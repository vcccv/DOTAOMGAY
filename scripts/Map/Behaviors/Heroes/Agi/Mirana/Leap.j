
scope MiranaLeap

    globals
        constant integer SKILL_INDEX_LEAP = GetHeroSKillIndexBySlot(HERO_INDEX_MIRANA, 3)

        private constant integer HY_KEY_FACING = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_ORDER_TRIG = 204
        private constant integer HY_KEY_ORDER_FLAG = 208
        private constant integer HY_KEY_REMAINING_DIST = 212
        private constant integer HY_KEY_TOTAL_DIST = 213
        private constant integer HY_KEY_LEAPING = 214

        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function IsAllyHeroFilter takes nothing returns boolean
        return IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitAlly(GetFilterUnit(), GetOwningPlayer(enumCaster))
    endfunction

    private function OnGrantAuraBuff takes nothing returns nothing
        local unit target = GetEnumUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e01R', 0, 0, 0)
        call UnitAddPermanentAbility(dummy, 'A0LO')
        call SetUnitAbilityLevel(dummy, 'A0LO', enumLevel)
        call UnitApplyTimedLife(dummy, 'BTLF', 10)
        set target = null
        set dummy = null
    endfunction

    private function ApplyLeapAura takes unit caster, integer level returns nothing
        local group g = AllocationGroup(222)
        set enumCaster = caster
        set enumLevel = level
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 775, Condition(function IsAllyHeroFilter))
        call ForGroup(g, function OnGrantAuraBuff)
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function OnLeapTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real remDist = LoadReal(HY, h, HY_KEY_REMAINING_DIST)
        local real totalDist = LoadReal(HY, h, HY_KEY_TOTAL_DIST)
        local real facing = LoadReal(HY, h, HY_KEY_FACING)
        local real nx = GetUnitX(caster) + 30 * Cos(facing * bj_DEGTORAD)
        local real ny = GetUnitY(caster) + 30 * Sin(facing * bj_DEGTORAD)
        local real maxHeight = 200
        local real height = (1 - remDist / totalDist) * maxHeight * 2
        if height > maxHeight then
            set height = maxHeight * 2 - height
        endif
        if IsUnitModelFlying(caster) == false then
            call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster) + RMaxBJ(height, 0), 0)
        endif
        if IsUnitType(caster, UNIT_TYPE_HERO) then
            call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
        endif
        call SetUnitX(caster, CoordinateX50(nx))
        call SetUnitY(caster, CoordinateY50(ny))
        call EXSetUnitFacing(caster, facing)
        call SaveReal(HY, h, HY_KEY_REMAINING_DIST, (remDist - 20) * 1.)
        if height < 1 and remDist - totalDist != 0 then
            call SaveBoolean(HY, GetHandleId(caster), HY_KEY_LEAPING, false)
            call EXSetUnitFacing(caster, facing)
            call SetUnitAnimation(caster, "stand")
            call UnitDecNoPathingCount(caster)
            if IsUnitModelFlying(caster) == false then
                call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster), 0)
            endif
            call PauseTimer(tm)
            call FlushChildHashtable(HY, h)
            call DestroyTimer(tm)
        endif
        set tm = null
        set caster = null
    endfunction

    // 跳跃
    function MiranaLeapOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0LN')
        local real distance = 350 + 50 * level
        local real facing = GetUnitFacing(caster)
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = CoordinateX50(sx + distance * Cos(facing * bj_DEGTORAD))
        local real ty = CoordinateY50(sy + distance * Sin(facing * bj_DEGTORAD))
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local trigger orderTrig = LoadTriggerHandle(HY, GetHandleId(caster), HY_KEY_ORDER_TRIG)
        set distance = SquareRoot((sx - tx) * (sx - tx) + (sy - ty) * (sy - ty))
        call ShowUnit(caster, false)
        call ShowUnit(caster, true)
        if LocalPlayer == GetOwningPlayer(caster) then
            call ClearSelection()
            call SelectUnit(caster, true)
        endif
        if distance > 100 then
            call UnitAddPermanentAbility(caster, 'Amrf')
            call UnitRemoveAbility(caster, 'Amrf')
            call UnitIncNoPathingCount(caster)
            call DisableTrigger(orderTrig)
            call IssueImmediateOrderById(caster, 851972)
            call EnableTrigger(orderTrig)
            call SaveReal(HY, h, HY_KEY_REMAINING_DIST, distance * 1.)
            call SaveReal(HY, h, HY_KEY_TOTAL_DIST, distance * 1.)
            call SaveReal(HY, h, HY_KEY_FACING, facing * 1.)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call TimerStart(tm, .025, true, function OnLeapTick)
            call SaveBoolean(HY, GetHandleId(caster), HY_KEY_LEAPING, true)
            call SaveBoolean(HY, GetHandleId(caster), HY_KEY_ORDER_FLAG, false)
            call ApplyLeapAura(caster, level)
        endif
        set caster = null
        set tm = null
        set orderTrig = null
    endfunction

endscope
