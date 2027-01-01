scope Pounce

    globals
        private constant real LEAP_DISTANCE = 700.
        private constant real LEAP_STEP = 28.
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24
        private constant integer HY_KEY_DEST_X = 47
        private constant integer HY_KEY_DEST_Y = 48
        private constant integer HY_KEY_ORIGIN_X = 189
        private constant integer HY_KEY_ORIGIN_Y = 190
        private constant integer HY_KEY_LIGHTNING = 196
    endglobals

    private function OnLeashUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer count = GetTriggerEvalCount(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local lightning link = LoadLightningHandle(HY, h, HY_KEY_LIGHTNING)
        local real anchorX = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real anchorY = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real pullX
        local real pullY
        local real prevX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real prevY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real angle
        local real movedDist = GetDistanceBetween(prevX, prevY, tx, ty)
        call SaveReal(HY, h, HY_KEY_LAST_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, ty * 1.)
        if movedDist > 100 or count > (3.5 / .03) or IsUnitMagicImmune(target) or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DestroyLightning(link)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call MoveLightning(link, true, anchorX, anchorY, tx, ty)
            if GetDistanceBetween(anchorX, anchorY, tx, ty) > 325 then
                set angle = Atan2(ty - anchorY, tx - anchorX)
                set pullX = anchorX + 325 * Cos(angle)
                set pullY = anchorY + 325 * Sin(angle)
                call SetUnitX(target, pullX)
                call SetUnitY(target, pullY)
            endif
        endif
        set trig = null
        set target = null
        set link = null
        return false
    endfunction

    private function AttachLeash takes unit caster, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local lightning link = AddLightning("PONC", true, GetUnitX(caster), GetUnitY(caster), GetUnitX(target), GetUnitY(target))
        call SetLightningColor(link, 1, 1, 1, 1)
        call SaveLightningHandle(HY, h, HY_KEY_LIGHTNING, link)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, GetUnitY(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target) * 1.)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnLeashUpdate))
        call UnitDamageTargetEx(caster, target, 1, 60 * level)
        call IssueTargetOrderById(caster, 851983, target)
        set trig = null
        set link = null
    endfunction

    private function OnLeapUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer count = GetTriggerEvalCount(trig)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real originX = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real originY = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local real destX = LoadReal(HY, h, HY_KEY_DEST_X)
        local real destY = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real travel = RMinBJ(LEAP_DISTANCE, count * LEAP_STEP)
        local real nextX = CoordinateX50(originX + travel * Cos(angle * bj_DEGTORAD))
        local real nextY = CoordinateY50(originY + travel * Sin(angle * bj_DEGTORAD))
        local real remainDist = GetDistanceBetween(nextX, nextY, destX, destY)
        local real peakHeight = 175
        local real flyHeight = (1 - remainDist / LEAP_DISTANCE) * peakHeight * 2
        local group enumGroup = AllocationGroup(428)
        local unit target
        if count == 1 then
            call SetUnitTimeScale(caster, 1.5)
        endif
        if flyHeight > peakHeight then
            set flyHeight = peakHeight * 2 - flyHeight
        endif
        if not IsUnitModelFlying(caster) then
            call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster) + RMaxBJ(flyHeight, 0), 0)
        endif
        if IsUnitType(caster, UNIT_TYPE_HERO) then
            call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
        endif
        call SetUnitX(caster, nextX)
        call SetUnitY(caster, nextY)
        call EXSetUnitFacing(caster, angle)
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, nextX, nextY, 95, Condition(function D8X))
        set target = FirstOfGroup(enumGroup)
        call DeallocateGroup(enumGroup)
        if remainDist < .01 or target != null or travel >= LEAP_DISTANCE then
            if not IsUnitModelFlying(caster) then
                call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster), 0)
            endif
            call SetUnitFacing(caster, angle)
            call SetUnitTimeScale(caster, 1)
            call SetUnitAnimation(caster, "stand")
            call UnitDecNoPathingCount(caster)
            call UnitRemoveAbility(caster, 'A1J6')
            call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 100)
            if target != null and IsUnitMagicImmune(target) == false then
                call StartTimedUnitFlag(target, 4408, 5)
                call AttachLeash(caster, target, level)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set target = null
        set enumGroup = null
        return false
    endfunction

    function PounceOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A1J7')
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real angle
        local real sx
        local real sy
        local real tx
        local real ty
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set angle = GetUnitFacing(caster)
        set sx = GetUnitX(caster)
        set sy = GetUnitY(caster)
        set tx = CoordinateX50(sx + LEAP_DISTANCE * Cos(angle * bj_DEGTORAD))
        set ty = CoordinateY50(sy + LEAP_DISTANCE * Sin(angle * bj_DEGTORAD))
        call UnitAddAbility(caster, 'Amrf')
        call UnitRemoveAbility(caster, 'Amrf')
        call UnitIncNoPathingCount(caster)
        call UnitAddPermanentAbility(caster, 'A1J6')
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnLeapUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, ty * 1.)
        set caster = null
        set trig = null
    endfunction

endscope
