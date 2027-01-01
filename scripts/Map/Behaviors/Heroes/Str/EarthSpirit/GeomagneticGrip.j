scope GeomagneticGrip

    //***************************************************************************
    //*
    //*  地磁之握
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_GEOMAGNETIC_GRIP = GetHeroSKillIndexBySlot(HERO_INDEX_EARTH_SPIRIT, 3)

        private constant integer GEOMAGNETIC_GRIP_ABILITY_ID = 'A2QI'
        private constant integer GRIP_SILENCE_DUMMY_ABIL_ID  = 'A2TG'

        private constant integer HY_KEY_CASTER            = 2
        private constant integer HY_KEY_DEST_X            = 6
        private constant integer HY_KEY_DEST_Y            = 7
        private constant integer HY_KEY_CUR_X             = 23
        private constant integer HY_KEY_CUR_Y             = 24
        private constant integer HY_KEY_EFFECT            = 32
        private constant integer HY_KEY_HIT_GROUP         = 187
        private constant integer HY_KEY_UNIT_OFFSET_ANGLE = 801
        private constant integer HY_KEY_UNIT_OFFSET_DIST  = 802
        private constant integer HY_KEY_PULLED_GROUP      = 803

        private integer enumLevel
        private integer enumPulledStone
        private unit    enumCaster
        private group   enumGroupRef
        private real    enumCenterX
        private real    enumCenterY
    endglobals

    function GeomagneticGripOnCast takes nothing returns nothing
        local unit  caster = GetTriggerUnit()
        local unit  target = GetSpellTargetUnit()
        local group g

        if target == null then
            set g        = AllocationGroup(174)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, GetSpellTargetX(), GetSpellTargetY(), 240, Condition(function EarthSpiritIsOwnedStoneFilter))
            if FirstOfGroup(g) == null then
                call EXStopUnit(caster)
                if IsUnitType(caster, UNIT_TYPE_HERO) then
                    call InterfaceErrorForPlayer(GetOwningPlayer(caster), "附近没有发现岩石")
                endif
            endif
            call DeallocateGroup(g)
        endif

        set g      = null
        set target = null
        set caster = null
    endfunction

    private function OnEnumFinishPull takes nothing returns nothing
        local unit target = GetEnumUnit()

        if GetUnitTypeId(target) != EARTH_SPIRIT_STONE_UNIT_ID then
            call SetUnitPathing(target, true)
        endif
        call SaveInteger(HY, GetHandleId(target), EARTH_SPIRIT_HY_GRIP_MOVING, 2)

        set target = null
    endfunction

    private function ApplyGripSilence takes unit target returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)

        call UnitAddAbility(dummy, GRIP_SILENCE_DUMMY_ABIL_ID)
        call SetUnitAbilityLevel(dummy, GRIP_SILENCE_DUMMY_ABIL_ID, enumLevel)
        call IssueTargetOrderById(dummy, 852668, target)

        set dummy = null
    endfunction

    private function OnEnumGripCollide takes nothing returns nothing
        local unit target = GetEnumUnit()

        if not IsUnitInGroup(target, enumGroupRef) then
            call GroupAddUnit(enumGroupRef, target)
            call ApplyGripSilence(target)
            if enumPulledStone == 1 then
                call UnitDamageTargetEx(enumCaster, target, 1, 50 * enumLevel)
            endif
        endif

        set target = null
    endfunction

    private function OnEnumMovePulledUnit takes nothing returns nothing
        local unit target      = GetEnumUnit()
        local integer uh       = GetHandleId(target)
        local real offsetAngle = LoadReal(HY, uh, HY_KEY_UNIT_OFFSET_ANGLE)
        local real offsetDist  = LoadReal(HY, uh, HY_KEY_UNIT_OFFSET_DIST)
        local real nextX       = enumCenterX + offsetDist * Cos(offsetAngle)
        local real nextY       = enumCenterY + offsetDist * Sin(offsetAngle)

        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\FlakCannons\\FlakTarget.mdl", nextX, nextY))
        if GetUnitTypeId(target) == EARTH_SPIRIT_STONE_UNIT_ID or GetUnitTypeId(target) == EARTH_SPIRIT_ROLLING_STONE_ID then
            set enumPulledStone = 1
            call SetUnitPosition(target, nextX, nextY)
            call SetUnitX(target, nextX)
            call SetUnitY(target, nextY)
        else
            call SetUnitX(target, nextX)
            call SetUnitY(target, nextY)
            call KillTreeByCircle(nextX, nextY, 100)
        endif

        set target = null
    endfunction

    private function OnEnumValidatePulledUnit takes nothing returns nothing
        local unit    target = GetEnumUnit()
        local integer uh     = GetHandleId(target)

        // 被击杀、进入强位移打断（4306）、无敌/隐藏态（B08V）或被巨石猛击踢走时中止拉拽
        if IsUnitDeath(target) or LoadInteger(HY, uh, 4306) == 1 or GetUnitAbilityLevel(target, 'B08V') > 0 or LoadInteger(HY, uh, EARTH_SPIRIT_HY_SMASH_MOVING) == 1 then
            call GroupRemoveUnit(enumGroupRef, target)
            call SaveInteger(HY, uh, EARTH_SPIRIT_HY_GRIP_MOVING, 2)
            if GetUnitTypeId(target) != EARTH_SPIRIT_STONE_UNIT_ID then
                call SetUnitPathing(target, true)
            endif
        endif

        set target = null
    endfunction

    private function OnGripMoveUpdate takes nothing returns boolean
        local trigger trig        = GetTriggeringTrigger()
        local integer h           = GetHandleId(trig)
        local unit    caster      = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group   pulledGroup = LoadGroupHandle(HY, h, HY_KEY_PULLED_GROUP)
        local real    destX       = LoadReal(HY, h, HY_KEY_DEST_X)
        local real    destY       = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real    curX        = LoadReal(HY, h, HY_KEY_CUR_X)
        local real    curY        = LoadReal(HY, h, HY_KEY_CUR_Y)
        local real    radian      = bj_DEGTORAD * AngleBetweenXY(curX, curY, destX, destY)
        local real    nextX
        local real    nextY
        local boolean finished    = false
        local group   hitGroup    = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group   enumGroup

        set enumPulledStone = 0
        set enumGroupRef    = pulledGroup
        call ForGroup(pulledGroup, function OnEnumValidatePulledUnit)

        if GetTriggerEvalCount(trig) > 200 or FirstOfGroup(pulledGroup) == null then
            set finished = true
        else
            set nextX = curX + 1000 * .03 * Cos(radian)
            set nextY = curY + 1000 * .03 * Sin(radian)
            if GetDistanceBetween(nextX, nextY, destX, destY) < 30 then
                set nextX    = destX
                set nextY    = destY
                set finished = true
            endif
            set nextX = CoordinateX50(nextX)
            set nextY = CoordinateY50(nextY)

            set enumGroupRef = pulledGroup
            set enumCenterX  = nextX
            set enumCenterY  = nextY
            call ForGroup(pulledGroup, function OnEnumMovePulledUnit)
            call SaveReal(HY, h, HY_KEY_CUR_X, nextX * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_Y, nextY * 1.)

            set enumGroup    = AllocationGroup(170)
            set TempUnit     = caster
            set enumGroupRef = hitGroup
            set enumCaster   = caster
            set enumLevel    = GetUnitAbilityLevel(caster, GEOMAGNETIC_GRIP_ABILITY_ID)
            call GroupEnumUnitsInArea(enumGroup, nextX, nextY, 180, Condition(function FilterLivingEnemyNotMagicImmune))
            call ForGroup(enumGroup, function OnEnumGripCollide)
            call DeallocateGroup(enumGroup)
            set enumGroup = null
        endif

        if finished then
            call ForGroup(pulledGroup, function OnEnumFinishPull)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call DeallocateGroup(hitGroup)
            call DeallocateGroup(pulledGroup)
        endif

        set caster      = null
        set trig        = null
        set hitGroup    = null
        set pulledGroup = null
        return false
    endfunction

    private function OnEnumStartPull takes nothing returns nothing
        local unit    target = GetEnumUnit()
        local integer uh     = GetHandleId(target)

        call SetUnitPathing(target, false)
        call SaveInteger(HY, uh, EARTH_SPIRIT_HY_GRIP_MOVING, 1)
        call SaveReal(HY, uh, HY_KEY_UNIT_OFFSET_ANGLE, bj_DEGTORAD * AngleBetweenXY(enumCenterX, enumCenterY, GetUnitX(target), GetUnitY(target)) * 1.)
        call SaveReal(HY, uh, HY_KEY_UNIT_OFFSET_DIST, GetDistanceBetween(enumCenterX, enumCenterY, GetUnitX(target), GetUnitY(target)) * 1.)

        set target = null
    endfunction

    function GeomagneticGripOnSpellEffect takes nothing returns nothing
        local unit    caster = GetTriggerUnit()
        local unit    target = GetSpellTargetUnit()
        local trigger trig
        local integer h
        local real    curX   = GetUnitX(target)
        local real    curY   = GetUnitY(target)
        local real    destX  = GetUnitX(caster)
        local real    destY  = GetUnitY(caster)
        local real    angleDeg = AngleBetweenXY(destX, destY, curX, curY)
        local group   g

        if target == null then
            set g        = AllocationGroup(171)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, GetSpellTargetX(), GetSpellTargetY(), 240, Condition(function EarthSpiritIsOwnedStoneFilter))
            if FirstOfGroup(g) == null then
                call DeallocateGroup(g)
                set caster = null
                set g      = null
                return
            endif
            set target = FirstOfGroup(g)
            call DeallocateGroup(g)
        endif

        set g = AllocationGroup(172)
        call GroupAddUnit(g, target)
        set curX     = GetUnitX(target)
        set curY     = GetUnitY(target)
        set angleDeg = AngleBetweenXY(destX, destY, curX, curY)

        set trig        = CreateTrigger()
        set h           = GetHandleId(trig)
        set enumCenterX = curX
        set enumCenterY = curY
        call ForGroup(g, function OnEnumStartPull)

        set destX = destX + 100 * Cos(angleDeg * bj_DEGTORAD)
        set destY = destY + 100 * Sin(angleDeg * bj_DEGTORAD)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnGripMoveUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DEST_X, destX * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, destY * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_X, curX * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, curY * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(173))
        call SaveGroupHandle(HY, h, HY_KEY_PULLED_GROUP, g)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\MagneticGripTarget.mdx", target, "chest"))

        set caster = null
        set trig   = null
        set g      = null
        set target = null
    endfunction

endscope
