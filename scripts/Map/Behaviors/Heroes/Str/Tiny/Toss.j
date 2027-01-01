scope Toss

    //***************************************************************************
    //*
    //*  投掷
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_TOSS = GetHeroSKillIndexBySlot(HERO_INDEX_TINY, 2)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_REFLECTED = 0
        private constant integer HY_KEY_TOSSED = 2
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DEST_UNIT = 30
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_ORIGIN_DEST_X = 282
        private constant integer HY_KEY_ORIGIN_DEST_Y = 283

        private unit enumCaster
        private real enumLandingDamage
        private constant key PENDING_TOSSED_UNIT
        private constant key PENDING_CASTER_DEATH
        private boolean watchingRemovals = false
    endglobals

    private function LandingDamageEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitType(target, UNIT_TYPE_STRUCTURE) then
            call UnitDamageTargetEx(enumCaster, target, 1, enumLandingDamage / 3)
        else
            call UnitDamageTargetEx(enumCaster, target, 1, enumLandingDamage)
        endif
        set target = null
    endfunction

    private function ApplyLandingDamage takes unit caster, real x, real y, real radius, real damage returns nothing
        local group g = AllocationGroup(284)

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function DWX))
        set enumCaster = caster
        set enumLandingDamage = damage
        call ForGroup(g, function LandingDamageEnum)
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function PickUnitFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean valid = IsAliveNotStrucNotWard(candidate) and candidate != Roshan and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit)) and (IsUnitEnemy(candidate, GetOwningPlayer(TempUnit)) or IsUnitType(candidate, UNIT_TYPE_HERO) == false or LoadBoolean(HY, GetPlayerId(GetOwningPlayer(candidate)), 139) == false)

        set candidate = null
        return valid
    endfunction

    private function PickNearestUnit takes unit caster, real radius returns unit
        local unit nearest = null
        local group g = AllocationGroup(285)

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), radius, Condition(function PickUnitFilter))
        if IsUnitWard(caster) then
            call GroupRemoveUnit(g, PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))])
        else
            call GroupRemoveUnit(g, caster)
        endif
        set nearest = GetClosestUnitInGroup(g, GetUnitX(caster), GetUnitY(caster))
        call DeallocateGroup(g)
        set TempUnit = nearest
        set nearest = null
        set g = null
        return TempUnit
    endfunction

    private function OnFlightUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer tick = GetTriggerEvalCount(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit tossed = LoadUnitHandle(HY, h, HY_KEY_TOSSED)
        local unit destUnit = LoadUnitHandle(HY, h, HY_KEY_DEST_UNIT)
        local real origDestX = LoadReal(HY, h, HY_KEY_ORIGIN_DEST_X)
        local real origDestY = LoadReal(HY, h, HY_KEY_ORIGIN_DEST_Y)
        local real x1 = GetUnitX(tossed)
        local real y1 = GetUnitY(tossed)
        local real x2
        local real y2
        local real angle
        local real remainDist
        local real stepDist
        local real heightOffset
        local real nextX
        local real nextY
        local location rippleLoc
        local integer growLevel = GetUnitAbilityLevel(caster, 'A0CY')
        local integer tossLevel = LoadInteger(HY, h, HY_KEY_LEVEL)

        if destUnit != null then
            set x2 = GetUnitX(destUnit)
            set y2 = GetUnitY(destUnit)
        endif
        if destUnit == null or GetDistanceBetween(origDestX, origDestY, x2, y2) > 1000 then
            set x2 = origDestX
            set y2 = origDestY
        endif

        set angle = AngleBetweenXY(x1, y1, x2, y2)
        set remainDist = GetDistanceBetween(x1, y1, x2, y2)
        set stepDist = remainDist / IMaxBJ(58 - tick, 1)
        set heightOffset = (tick - 29) * (tick - 29)
        set nextX = x1 + stepDist * Cos(angle * bj_DEGTORAD)
        set nextY = y1 + stepDist * Sin(angle * bj_DEGTORAD)

        if tick < 58 then
            if not IsUnitModelFlying(tossed) then
                call SetUnitFlyHeight(tossed, 775 - heightOffset, 0)
            endif
            if IsUnitType(tossed, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(tossed), 99, true)
            endif
            call SetUnitPosition(tossed, nextX, nextY)
        else
            if not IsUnitModelFlying(tossed) then
                call SetUnitFlyHeight(tossed, GetUnitDefaultFlyHeight(tossed), 0)
            endif
            call PauseUnit(tossed, false)
            call SetUnitPathing(tossed, true)
            call SetUnitPosition(tossed, x2, y2)
            // 共享投掷滞空标记 4268
            call SaveInteger(HY, GetHandleId(tossed), 4268, 2)

            set rippleLoc = Location(x2, y2)
            call TerrainDeformationRippleBJ(.2, true, rippleLoc, 1., 300., 96., 1, 64.)
            call RemoveLocation(rippleLoc)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitX(tossed), GetUnitY(tossed)))

            if IsUnitEnemy(tossed, GetOwningPlayer(caster)) then
                if IsUnitScepterUpgraded(caster) then
                    call UnitDamageTargetEx(caster, tossed, 1, (.2 + .15 * (growLevel + 1)) * 75 * tossLevel)
                else
                    call UnitDamageTargetEx(caster, tossed, 1, (.2 + .15 * growLevel) * 75 * tossLevel)
                endif
            endif

            if LoadBoolean(HY, h, HY_KEY_IS_REFLECTED) == false and destUnit != null and IsUnitEnemy(destUnit, GetOwningPlayer(caster)) and GetUnitAbilityLevel(destUnit, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false then
                call SaveInteger(OtherHashTable2, 'A3E9', 0, tossLevel)
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, destUnit)
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                call ExecuteFunc("TossOnEchoShellReflect")
            endif

            call KillTreeByCircle(x2, y2, 300)
            call ApplyLandingDamage(caster, x2, y2, 300, 75 * tossLevel)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set caster = null
        set tossed = null
        set destUnit = null
        set rippleLoc = null
        return false
    endfunction

    private function Launch takes unit caster, unit tossed, unit destUnit, integer level, boolean isReflected returns nothing
        local trigger trig
        local integer h
        local real x
        local real y

        if destUnit != null then
            set x = GetUnitX(destUnit)
            set y = GetUnitY(destUnit)
        else
            set x = GetItemX(GetSpellTargetItem())
            set y = GetItemY(GetSpellTargetItem())
        endif

        if GetUnitTypeId(caster) == 'e00C' or GetUnitTypeId(caster) == 'e00E' then
            if destUnit == null then
                set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
                if GetOwningPlayer(destUnit) == GetOwningPlayer(caster) then
                    set destUnit = PickNearestUnit(caster, 500 + 200 * level)
                endif
                if tossed == null or destUnit == null then
                    return
                endif
            endif
        else
            if IsUnitEnemy(caster, GetOwningPlayer(tossed)) and not isReflected then
                call IssueTargetOrderById(caster, 851983, tossed)
            endif
        endif

        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call PauseUnit(tossed, true)
        call SetUnitPathing(tossed, false)
        if not IsUnitModelFlying(tossed) then
            call UnitAddPermanentAbility(tossed, 'Amrf')
            call UnitRemoveAbility(tossed, 'Amrf')
        endif
        // 共享投掷滞空标记 4268
        call SaveInteger(HY, GetHandleId(tossed), 4268, 1)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TOSSED, tossed)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)
        call SaveUnitHandle(HY, h, HY_KEY_DEST_UNIT, destUnit)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Abilities\\Spells\\Human\\FlakCannons\\FlakTarget.mdl", tossed, "origin"))
        call SaveReal(HY, h, HY_KEY_ORIGIN_DEST_X, x)
        call SaveReal(HY, h, HY_KEY_ORIGIN_DEST_Y, y)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnFlightUpdate))

        set tossed = null
        set trig = null
    endfunction

    // 起手与出手之间每个施法者只保留自己的候选，出手后由飞行触发器接管。
    private function ClearPending takes unit caster returns nothing
        local integer h = GetHandleId(caster)
        local trigger watch = LoadTriggerHandle(ExtraHT, h, PENDING_CASTER_DEATH)
        call RemoveSavedHandle(ExtraHT, h, PENDING_TOSSED_UNIT)
        if watch != null then
            call RemoveSavedHandle(ExtraHT, h, PENDING_CASTER_DEATH)
            call DestroyTrigger(watch)
        endif
        set watch = null
    endfunction

    private function OnCasterDeath takes nothing returns boolean
        call ClearPending(GetTriggerUnit())
        return false
    endfunction

    private function OnCasterRemoved takes nothing returns boolean
        if HaveSavedHandle(ExtraHT, GetHandleId(GetIndexedUnit()), PENDING_CASTER_DEATH) then
            call ClearPending(GetIndexedUnit())
        endif
        return true
    endfunction

    function TossOnSpellEndcast takes nothing returns nothing
        call ClearPending(GetTriggerUnit())
    endfunction

    function TossOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit tossed = LoadUnitHandle(ExtraHT, GetHandleId(caster), PENDING_TOSSED_UNIT)
        call ClearPending(caster)
        if tossed != null and UnitAlive(tossed) then
            call Launch(caster, tossed, GetSpellTargetUnit(), GetUnitAbilityLevel(caster, 'A0BZ'), false)
        endif
        set tossed = null
        set caster = null
    endfunction

    function TossOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit destination = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)
        local unit tossed = PickNearestUnit(caster, 300)

        // 反弹直接传递被投单位，不经过反弹者自己的施法前摇。
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
        call PlayLotusReflectEffect(caster)
        if tossed != null then
            call Launch(caster, tossed, destination, level, true)
        endif
        set destination = null

        set caster = null
        set tossed = null
    endfunction

    function TossOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit tossed = PickNearestUnit(caster, 300)
        local trigger watch

        call ClearPending(caster)
        if GetUnitTypeId(caster) != 'e00C' and GetUnitTypeId(caster) != 'e00E' then
            if tossed == null then
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0DA'))
            elseif GetSpellTargetItem() != null and ZNX(GetItemTypeId(GetSpellTargetItem())) == false then
                set tossed = null
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), "必须以符文为目标")
            endif
        endif

        if tossed != null then
            if not watchingRemovals then
                set watchingRemovals = true
                call OnUnitDeindex(function OnCasterRemoved)
            endif
            set watch = CreateTrigger()
            call TriggerRegisterUnitEvent(watch, caster, EVENT_UNIT_DEATH)
            call TriggerAddCondition(watch, Condition(function OnCasterDeath))
            call SaveTriggerHandle(ExtraHT, GetHandleId(caster), PENDING_CASTER_DEATH, watch)
            call SaveUnitHandle(ExtraHT, GetHandleId(caster), PENDING_TOSSED_UNIT, tossed)
            set watch = null
        endif
        set caster = null
        set tossed = null
    endfunction

endscope
