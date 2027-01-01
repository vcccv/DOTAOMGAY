scope BoulderSmash

    //***************************************************************************
    //*
    //*  巨石猛击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_BOULDER_SMASH = GetHeroSKillIndexBySlot(HERO_INDEX_EARTH_SPIRIT, 1)

        private constant integer BOULDER_SMASH_ABILITY_ID = 'A2QM'
        private constant integer HY_KEY_CHASE_TRIGGER     = 'A2UU'
        private constant integer HY_KEY_CHASE_TARGET      = 0
        private constant integer HY_KEY_CHASE_ORDER       = 0
        private constant integer HY_KEY_CHASE_CASTER      = 1

        private constant integer HY_KEY_CASTER        = 2
        private constant integer HY_KEY_DEST_X        = 6
        private constant integer HY_KEY_DEST_Y        = 7
        private constant integer HY_KEY_TARGET        = 17
        private constant integer HY_KEY_CUR_X         = 23
        private constant integer HY_KEY_CUR_Y         = 24
        private constant integer HY_KEY_STAGE         = 34
        private constant integer HY_KEY_HIT_GROUP     = 187
        private constant integer HY_KEY_HOMING_TARGET = 810

        private group   enumHitGroup
        private unit    enumCaster
        private integer enumLevel
        private real    enumDamage
        private unit    enumMagnetizedHero
        private integer enumIsStone
        private unit    enumHomingCandidate
        private real    enumHomingMinDist
    endglobals

    // -------------------------------------------------------------------------
    // 远距离指定单位施法时自动走向目标并在进入 200 范围后补发施法指令
    // -------------------------------------------------------------------------
    private function OnApproachTargetUpdate takes nothing returns boolean
        local trigger trig         = GetTriggeringTrigger()
        local integer h            = GetHandleId(trig)
        local unit    caster       = LoadUnitHandle(HY, h, HY_KEY_CHASE_CASTER)
        local integer uh           = GetHandleId(caster)
        local unit    target       = LoadUnitHandle(HY, h, HY_KEY_CHASE_TARGET)
        local integer currentOrder = GetUnitCurrentOrder(caster)

        if currentOrder != LoadInteger(HY, h, HY_KEY_CHASE_ORDER) then
            if currentOrder != 851973 then
                call DestroyTrigger(trig)
                call FlushChildHashtable(HY, h)
                call RemoveSavedHandle(HY, uh, HY_KEY_CHASE_TRIGGER)
            else
                call IssuePointOrderById(caster, 851986, GetUnitX(target), GetUnitY(target))
            endif
        else
            if GetUnitDistanceEx(caster, target) <= 200 then
                call DestroyTrigger(trig)
                call FlushChildHashtable(HY, h)
                call RemoveSavedHandle(HY, uh, HY_KEY_CHASE_TRIGGER)
                call IssueTargetOrderById(caster, 852189, target)
            endif
        endif

        set target = null
        set caster = null
        set trig   = null
        return false
    endfunction

    private function ApproachTargetToSmash takes unit caster, unit target returns nothing
        local trigger trig
        local integer h
        local integer uh = GetHandleId(caster)

        if HaveSavedHandle(HY, uh, HY_KEY_CHASE_TRIGGER) then
            set trig = LoadTriggerHandle(HY, uh, HY_KEY_CHASE_TRIGGER)
            set h    = GetHandleId(trig)
        else
            set trig = CreateTrigger()
            set h    = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .02, true)
            call TriggerAddCondition(trig, Condition(function OnApproachTargetUpdate))
            call SaveTriggerHandle(HY, uh, HY_KEY_CHASE_TRIGGER, trig)
            call SaveUnitHandle(HY, h, HY_KEY_CHASE_CASTER, caster)
        endif

        call IssueTargetOrderById(caster, 851986, target)
        call SaveUnitHandle(HY, h, HY_KEY_CHASE_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_CHASE_ORDER, 851986)

        set trig = null
    endfunction

    private function ValidateGroundCastStone takes nothing returns nothing
        local unit  caster = GetTriggerUnit()
        local group g      = AllocationGroup(185)

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 205, Condition(function EarthSpiritIsOwnedStoneFilter))
        if FirstOfGroup(g) == null then
            call EXStopUnit(caster)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), "无效目标")
            endif
        endif
        call DeallocateGroup(g)

        set caster = null
        set g      = null
    endfunction

    private function HandleDistantUnitCast takes nothing returns nothing
        if GetUnitDistanceEx(GetTriggerUnit(), GetSpellTargetUnit()) > 200 then
            call ApproachTargetToSmash(GetTriggerUnit(), GetSpellTargetUnit())
        endif
    endfunction

    function BoulderSmashOnCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if target == null then
            call ValidateGroundCastStone()
        elseif GetUnitDistanceEx(caster, target) > 170 and GetUnitTypeId(target) != 'n00L' then
            call HandleDistantUnitCast()
        elseif GetUnitTypeId(target) == 'n00L' then
            call EXStopUnit(caster)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), "无效目标")
            endif
        endif

        set target = null
        set caster = null
    endfunction

    // -------------------------------------------------------------------------
    // 残岩撞击磁化目标时向全图磁化敌方英雄同步传递眩晕
    // -------------------------------------------------------------------------
    private function IsMagnetizedEnemyHeroFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok     = not IsUnitDeath(candidate) and IsUnitEnemy(enumCaster, GetOwningPlayer(candidate)) and not IsUnitWard(candidate) and IsUnitType(candidate, UNIT_TYPE_HERO) and LoadInteger(HY, GetHandleId(candidate), EARTH_SPIRIT_HY_MAGNETIZE_FLAG) == 1

        set candidate = null
        return ok
    endfunction

    private function OnEnumApplySmashStun takes nothing returns nothing
        call CommonUnitAddStun(GetEnumUnit(), .25 + .5 * enumLevel, false)
    endfunction

    private function ApplySmashStunWithMagnetize takes unit target returns nothing
        local group g = AllocationGroup(180)

        if LoadInteger(HY, GetHandleId(target), EARTH_SPIRIT_HY_MAGNETIZE_FLAG) == 1 then
            call GroupEnumUnitsInRange(g, 0, 0, 99999, Condition(function IsMagnetizedEnemyHeroFilter))
        endif
        call GroupAddUnit(g, target)
        call ForGroup(g, function OnEnumApplySmashStun)
        call DeallocateGroup(g)

        set g = null
    endfunction

    // -------------------------------------------------------------------------
    // 巨石飞行与沿途碰撞结算
    // -------------------------------------------------------------------------
    private function OnEnumSmashCollide takes nothing returns nothing
        local unit target = GetEnumUnit()

        if not IsUnitInGroup(target, enumHitGroup) then
            call GroupAddUnit(enumHitGroup, target)
            call UnitDamageTargetEx(enumCaster, target, 1, enumDamage)
            if enumIsStone == 1 then
                call ApplySmashStunWithMagnetize(target)
            endif
            if IsUnitType(target, UNIT_TYPE_HERO) and LoadInteger(HY, GetHandleId(target), EARTH_SPIRIT_HY_MAGNETIZE_FLAG) == 1 then
                set enumMagnetizedHero = target
            endif
        endif

        set target = null
    endfunction

    private function OnSmashMoveUpdate takes nothing returns boolean
        local trigger trig         = GetTriggeringTrigger()
        local integer h            = GetHandleId(trig)
        local unit    caster       = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit    target       = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real    dx           = LoadReal(HY, h, HY_KEY_DEST_X)
        local real    dy           = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real    curX         = LoadReal(HY, h, HY_KEY_CUR_X)
        local real    curY         = LoadReal(HY, h, HY_KEY_CUR_Y)
        local real    radian
        local real    nextX
        local real    nextY
        local boolean finished     = false
        local group   hitGroup     = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group   enumGroup
        local unit    homingTarget = LoadUnitHandle(HY, h, HY_KEY_HOMING_TARGET)
        local integer targetHandle = GetHandleId(target)

        if homingTarget != null then
            set dx = GetUnitX(homingTarget)
            set dy = GetUnitY(homingTarget)
        endif

        set radian = bj_DEGTORAD * AngleBetweenXY(GetUnitX(target), GetUnitY(target), dx, dy)
        set nextX  = curX + 1200 * .03 * Cos(radian)
        set nextY  = curY + 1200 * .03 * Sin(radian)
        if GetDistanceBetween(nextX, nextY, dx, dy) < (5 + 1200 * .03) then
            set nextX    = dx
            set nextY    = dy
            set finished = true
        endif
        set nextX = CoordinateX50(nextX)
        set nextY = CoordinateY50(nextY)

        set enumHitGroup       = hitGroup
        set enumCaster         = caster
        set enumLevel          = GetUnitAbilityLevel(caster, BOULDER_SMASH_ABILITY_ID)
        set enumDamage         = 50 * enumLevel
        set enumMagnetizedHero = null

        // 4306 为其他强位移打断标记，B08V 为无敌/隐藏态，4336 为地磁之握拉拽冲突标记
        if LoadInteger(HY, targetHandle, 4306) == 1 or GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitAbilityLevel(target, 'B08V') > 0 or LoadInteger(HY, targetHandle, EARTH_SPIRIT_HY_GRIP_MOVING) == 1 or (homingTarget == null and GetTriggerEvalCount(trig) > 200) then
            set finished = true
        else
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\FlakCannons\\FlakTarget.mdl", nextX, nextY))
            if GetUnitTypeId(target) == EARTH_SPIRIT_STONE_UNIT_ID or GetUnitTypeId(target) == EARTH_SPIRIT_ROLLING_STONE_ID then
                set enumIsStone = 1
                call SetUnitPosition(target, nextX, nextY)
                call SetUnitX(target, CoordinateX50(nextX))
                call SetUnitY(target, CoordinateY50(nextY))
            else
                set enumIsStone = 0
                call SetUnitX(target, CoordinateX50(nextX))
                call SetUnitY(target, CoordinateY50(nextY))
            endif
            call KillTreeByCircle(nextX, nextY, 150)
            call SaveReal(HY, h, HY_KEY_CUR_X, nextX * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_Y, nextY * 1.)

            set enumGroup = AllocationGroup(181)
            set TempUnit  = caster
            // 碰撞目标排除建筑、守卫和魔免单位。
            call GroupEnumUnitsInArea(enumGroup, nextX, nextY, 225, Condition(function FilterLivingEnemyNotMagicImmune))
            call GroupRemoveUnit(enumGroup, target)
            call ForGroup(enumGroup, function OnEnumSmashCollide)
            call DeallocateGroup(enumGroup)

            if enumMagnetizedHero != null and enumIsStone == 1 then
                set enumGroup           = AllocationGroup(182)
                set enumHomingCandidate = null
                set enumHomingMinDist   = 9999
                call GroupEnumUnitsInArea(enumGroup, GetUnitX(enumMagnetizedHero), GetUnitY(enumMagnetizedHero), 625, Condition(function IsMagnetizedEnemyHeroFilter))
                call DeallocateGroup(enumGroup)
                if enumHomingCandidate != null then
                    set homingTarget = enumHomingCandidate
                    call SaveUnitHandle(HY, h, HY_KEY_HOMING_TARGET, homingTarget)
                    set finished = false
                endif
            endif
            set enumGroup = null
        endif

        if finished then
            if GetUnitTypeId(target) != EARTH_SPIRIT_STONE_UNIT_ID then
                call SetUnitPathing(target, true)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call DeallocateGroup(hitGroup)
            call SaveInteger(HY, targetHandle, EARTH_SPIRIT_HY_SMASH_MOVING, 2)
            if GetTriggerEventId() != EVENT_WIDGET_DEATH then
                if not IsPlayerAlly(GetOwningPlayer(caster), GetOwningPlayer(target)) then
                    call UnitDamageTargetEx(enumCaster, target, 1, enumDamage)
                endif
            endif
        endif

        set target       = null
        set trig         = null
        set hitGroup     = null
        set caster       = null
        set homingTarget = null
        return false
    endfunction

    private function LaunchBoulderSmash takes nothing returns nothing
        local unit    target   = GetSpellTargetUnit()
        local unit    caster   = GetTriggerUnit()
        local trigger trig     = CreateTrigger()
        local integer h        = GetHandleId(trig)
        local real    angleDeg
        local real    dx
        local real    dy
        local real    x        = GetUnitX(caster)
        local real    y        = GetUnitY(caster)
        local integer i        = -1
        local boolean found    = false
        local real    range    = 400 + 100 * GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local group   g

        if target == null then
            set g        = AllocationGroup(183)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, x, y, 225, Condition(function EarthSpiritIsOwnedStoneFilter))
            set target = GetClosestUnitInGroup(g, x, y)
            call DeallocateGroup(g)
            set g        = null
            set angleDeg = AngleBetweenXY(GetUnitX(target), GetUnitY(target), GetSpellTargetX(), GetSpellTargetY())
        else
            set angleDeg = AngleBetweenUnit(caster, target)
        endif

        if target == null then
            set caster = null
            set trig   = null
            return
        endif

        if GetUnitTypeId(target) == EARTH_SPIRIT_STONE_UNIT_ID then
            set range = 2000
        endif
        set range = range + GetUnitCastRangeBonus(caster)

        // 从最远落点向回步进，避免停留在不可通行的悬崖区域
        loop
            exitwhen found or i == R2I(range / 25)
            set i  = i + 1
            set dx = CoordinateX50(GetUnitX(target) + (range - i * 25) * Cos(angleDeg * bj_DEGTORAD))
            set dy = CoordinateY50(GetUnitY(target) + (range - i * 25) * Sin(angleDeg * bj_DEGTORAD))
            if not IsPointInRegion(TerrainCliffRegion, dx * 1., dy * 1.) then
                set found = true
            endif
        endloop

        call SetUnitPathing(target, false)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnSmashMoveUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_DEST_X, dx * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, dy * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, GetUnitY(target) * 1.)
        call SaveInteger(HY, h, HY_KEY_STAGE, 0)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(184))
        call SaveUnitHandle(HY, h, HY_KEY_HOMING_TARGET, null)
        call SaveInteger(HY, GetHandleId(target), EARTH_SPIRIT_HY_SMASH_MOVING, 1)

        set target = null
        set caster = null
        set trig   = null
    endfunction

    function BoulderSmashOnSpellEffect takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchBoulderSmash()
        endif
    endfunction

endscope
