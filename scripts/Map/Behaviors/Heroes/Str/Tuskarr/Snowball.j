scope Snowball

    //***************************************************************************
    //*
    //*  雪球
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SNOWBALL = GetHeroSKillIndexBySlot(HERO_INDEX_TUSKARR, 2)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DUMMY_TAG = 19
        private constant integer HY_KEY_PASSENGER_GROUP = 22
        private constant integer HY_KEY_BALL_DUMMY = 45
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48
        private constant integer HY_KEY_HIT_GROUP = 133
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_STEP_DIST = 671

        private group enumHitGroup
        private unit enumCaster
        private unit enumTarget
        private integer enumLevel
        private real releaseX
        private real releaseY
    endglobals

    private function ReleaseUnitEnum takes nothing returns nothing
        local unit passenger = GetEnumUnit()

        call ShowUnit(passenger, true)
        call UnitRemoveAbility(passenger, 'A04R')
        call SetUnitInvulnerable(passenger, false)
        call PauseUnit(passenger, false)
        if IsUnitType(passenger, UNIT_TYPE_HERO) then
            call SetUnitPosition(passenger, releaseX, releaseY)
            call SelectUnitForPlayerSingle(passenger, GetOwningPlayer(passenger))
        else
            call SetUnitX(passenger, releaseX)
            call SetUnitY(passenger, releaseY)
        endif
        if passenger == enumCaster and enumTarget != null then
            call IssueTargetOrderById(enumCaster, 851983, enumTarget)
        endif
        call DestroyEffect(AddSpecialEffect("war3mapImported\\ChainFreeze_F6.mdx", GetUnitX(passenger), GetUnitY(passenger)))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FrostWyrmMissile\\FrostWyrmMissile.mdl", GetUnitX(passenger), GetUnitY(passenger)))

        set passenger = null
    endfunction

    private function DamageTargetEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitInGroup(target, enumHitGroup) == false then
            call GroupAddUnit(enumHitGroup, target)
            call UnitDamageTargetEx(enumCaster, target, 1, 40 * enumLevel + 40)
            call CommonUnitAddStun(target, .25 * enumLevel + .25, false)
        endif
        set target = null
    endfunction

    private function OnRollUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit ballDummy = LoadUnitHandle(HY, h, HY_KEY_BALL_DUMMY)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real stepDist = LoadReal(HY, h, HY_KEY_STEP_DIST)
        local real angle = AngleBetweenXY(GetUnitX(ballDummy), GetUnitY(ballDummy), tx, ty) * bj_DEGTORAD
        local real x = GetUnitX(ballDummy) + stepDist * Cos(angle)
        local real y = GetUnitY(ballDummy) + stepDist * Sin(angle)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group g
        local integer tick = GetTriggerEvalCount(trig)
        local real scale = RMinBJ(2.5 + tick * .02, 10)
        local real radius = 225 + 40 * (tick * .02)

        set enumLevel = GetUnitAbilityLevel(caster, 'A1S7')
        set TempUnit = caster
        set enumHitGroup = hitGroup
        set enumCaster = caster
        set enumTarget = target

        call SetUnitX(ballDummy, x)
        call SetUnitY(ballDummy, y)
        call SetUnitFacing(ballDummy, angle * bj_RADTODEG - 180)
        call SetUnitScale(ballDummy, scale, scale, scale)

        if GetDistanceBetween(x, y, tx, ty) < stepDist * 2 or tick == 150 then
            call KillTreeByCircle(x, y, 200)
            set g = AllocationGroup(452)
            call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function DamageTargetEnum)
            call DeallocateGroup(g)
            set g = null

            set releaseX = x
            set releaseY = y
            set g = LoadGroupHandle(HY, h, HY_KEY_PASSENGER_GROUP)
            call ForGroup(g, function ReleaseUnitEnum)
            call DeallocateGroup(g)
            call DeallocateGroup(hitGroup)
            call KillUnit(ballDummy)
            call DestroyTrigger(trig)

            if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false then
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                call SaveInteger(OtherHashTable2, 'A3E9', 0, LoadInteger(HY, h, HY_KEY_LEVEL))
                call ExecuteFunc("SnowballOnEchoShellReflect")
            endif
            call FlushChildHashtable(HY, h)
        else
            if ModuloInteger(tick, 5) == 0 then
                call KillTreeByCircle(x, y, 200)
                set g = AllocationGroup(453)
                call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterLivingEnemyNonStructureNonWard))
                call ForGroup(g, function DamageTargetEnum)
                call DeallocateGroup(g)
                set g = null
            endif
        endif

        set trig = null
        set caster = null
        set ballDummy = null
        set hitGroup = null
        set target = null
        set g = null
        return false
    endfunction

    private function GatherUnitEnum takes nothing returns nothing
        local unit passenger = GetEnumUnit()

        call DestroyEffect(AddSpecialEffect("war3mapImported\\ChainFreeze_F6.mdx", GetUnitX(passenger), GetUnitY(passenger)))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FrostWyrmMissile\\FrostWyrmMissile.mdl", GetUnitX(passenger), GetUnitY(passenger)))
        call ShowUnit(passenger, false)
        call UnitAddPermanentAbility(passenger, 'A04R')
        call SetUnitInvulnerable(passenger, true)
        call PauseUnit(passenger, true)
        set passenger = null
    endfunction

    private function IsValidPassengerFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local player ownerPlayer = GetOwningPlayer(candidate)
        local boolean valid = false

        if IsUnitAlly(enumCaster, ownerPlayer) and (ownerPlayer == GetOwningPlayer(enumCaster) or (LoadBoolean(HY, GetHandleId(ownerPlayer), 139) == false and IsUnitType(candidate, UNIT_TYPE_HERO))) and IsAliveNotStrucNotWard(candidate) then
            set valid = true
        endif

        set candidate = null
        set ownerPlayer = null
        return valid
    endfunction

    private function Launch takes unit caster, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real angle = AngleBetweenXY(sx, sy, tx, ty) * bj_DEGTORAD
        local unit ballDummy = CreateUnit(GetOwningPlayer(caster), 'h0C3', sx, sy, GetUnitFacing(caster))
        local unit tagDummy
        local group passengerGroup = AllocationGroup(454)
        local real speed = 675

        set enumCaster = caster
        call GroupEnumUnitsInArea(passengerGroup, sx, sy, 255, Condition(function IsValidPassengerFilter))
        call ForGroup(passengerGroup, function GatherUnitEnum)

        set tagDummy = CreateUnit(GetOwningPlayer(caster), 'e00E', sx, sy, 0)
        call SetUnitTimeScale(ballDummy, 2)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnRollUpdate))

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY_TAG, tagDummy)
        call SaveUnitHandle(HY, h, HY_KEY_BALL_DUMMY, ballDummy)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_STEP_DIST, speed * .02)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_PASSENGER_GROUP, passengerGroup)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(455))

        set trig = null
        set ballDummy = null
        set tagDummy = null
        set passengerGroup = null
    endfunction

    function SnowballOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()

        call Launch(caster, GetSpellTargetUnit(), GetUnitAbilityLevel(caster, 'A1S7'))
        set caster = null
    endfunction

    function SnowballOnEchoShellReflect takes nothing returns nothing
        local unit reflectedCaster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)

        call PlayLotusReflectEffect(reflectedCaster)
        call Launch(reflectedCaster, reflectedCaster, LoadInteger(OtherHashTable2, 'A3E9', 0))
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
        set reflectedCaster = null
    endfunction

endscope
