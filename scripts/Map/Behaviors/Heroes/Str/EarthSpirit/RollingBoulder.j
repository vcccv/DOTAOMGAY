scope RollingBoulder

    //***************************************************************************
    //*
    //*  翻滚巨石
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ROLLING_BOULDER = GetHeroSKillIndexBySlot(HERO_INDEX_EARTH_SPIRIT, 2)

        private constant integer ROLLING_BOULDER_ABILITY_ID = 'A2TJ'
        private constant integer ROLLING_BOULDER_DUMMY_ID   = 'o01P'
        private constant integer ROLLING_SLOW_ABILITY_ID    = 'A2QN'
        private constant integer ROLLING_SLOW_BUFF_ID       = 'B0GK'

        private constant integer HY_KEY_CASTER         = 2
        private constant integer HY_KEY_EFFECT         = 5
        private constant integer HY_KEY_POS_X          = 6
        private constant integer HY_KEY_POS_Y          = 7
        private constant integer HY_KEY_DUMMY          = 19
        private constant integer HY_KEY_STONE_CONSUMED = 34
        private constant integer HY_KEY_ANGLE          = 137
        private constant integer HY_KEY_TRAVELED_DIST  = 138
        private constant integer HY_KEY_HIT_GROUP      = 187
        private constant integer HY_KEY_HOMING_TARGET  = 810

        private boolean enumHitHero
        private unit    enumCaster
        private group   enumHitGroup
        private integer enumLevel
        private unit    enumStoppedHero
        private real    enumDamage
        private integer enumStoneConsumed
        private unit    enumMagnetizedHero
        private real    enumHomingMinDist
    endglobals

    // -------------------------------------------------------------------------
    // 撞击磁化英雄时向全图磁化敌方英雄同步施加减速
    // -------------------------------------------------------------------------
    private function IsMagnetizedEnemyHeroFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok     = not IsUnitDeath(candidate) and IsUnitEnemy(enumCaster, GetOwningPlayer(candidate)) and not IsUnitWard(candidate) and IsUnitType(candidate, UNIT_TYPE_HERO) and LoadInteger(HY, GetHandleId(candidate), EARTH_SPIRIT_HY_MAGNETIZE_FLAG) == 1

        set candidate = null
        return ok
    endfunction

    private function OnEnumApplyRollSlow takes nothing returns nothing
        // CNX 为公共定时附加 Buff 技能助手
        call CNX(GetEnumUnit(), ROLLING_SLOW_ABILITY_ID, 1, 2, ROLLING_SLOW_BUFF_ID)
    endfunction

    private function ApplyRollSlowWithMagnetize takes unit target returns nothing
        local group g = AllocationGroup(175)

        if LoadInteger(HY, GetHandleId(target), EARTH_SPIRIT_HY_MAGNETIZE_FLAG) == 1 then
            call GroupEnumUnitsInRange(g, 0, 0, 99999, Condition(function IsMagnetizedEnemyHeroFilter))
        endif
        call GroupAddUnit(g, target)
        call ForGroup(g, function OnEnumApplyRollSlow)
        call DeallocateGroup(g)

        set g = null
    endfunction

    private function OnEnumRollCollide takes nothing returns nothing
        local unit target = GetEnumUnit()

        if not IsUnitInGroup(target, enumHitGroup) then
            call GroupAddUnit(enumHitGroup, target)
            if IsUnitType(target, UNIT_TYPE_HERO) then
                set enumHitHero     = true
                set enumStoppedHero = target
                if LoadInteger(HY, GetHandleId(target), EARTH_SPIRIT_HY_MAGNETIZE_FLAG) == 1 then
                    set enumMagnetizedHero = target
                endif
                if enumStoneConsumed == 1 then
                    call UnitDamageTargetEx(enumCaster, target, 1, enumDamage * 1.5)
                    call ApplyRollSlowWithMagnetize(target)
                else
                    call UnitDamageTargetEx(enumCaster, target, 1, enumDamage)
                endif
            else
                if enumStoneConsumed == 1 then
                    call UnitDamageTargetEx(enumCaster, target, 1, enumDamage * 1.5)
                else
                    call UnitDamageTargetEx(enumCaster, target, 1, enumDamage)
                endif
            endif
        endif

        set target = null
    endfunction

    private function OnRollMoveUpdate takes nothing returns boolean
        local trigger trig         = GetTriggeringTrigger()
        local integer h            = GetHandleId(trig)
        local unit    caster       = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group   hitGroup     = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group   enumGroup
        local unit    dummy        = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local real    x            = LoadReal(HY, h, HY_KEY_POS_X)
        local real    y            = LoadReal(HY, h, HY_KEY_POS_Y)
        local real    curX         = GetUnitX(caster)
        local real    curY         = GetUnitY(caster)
        local real    stepDist     = GetDistanceBetween(x, y, curX, curY)
        local real    nextX
        local real    nextY
        local real    angleDeg     = LoadReal(HY, h, HY_KEY_ANGLE)
        local real    speed        = 800
        local integer consumed     = LoadInteger(HY, h, HY_KEY_STONE_CONSUMED)
        local real    traveledDist = LoadReal(HY, h, HY_KEY_TRAVELED_DIST)
        local boolean finished     = false
        local unit    homingTarget = LoadUnitHandle(HY, h, HY_KEY_HOMING_TARGET)
        local integer evalCount    = GetTriggerEvalCount(trig)

        set enumHitHero = false
        call SetUnitTimeScale(caster, 3)
        call SetUnitFacing(caster, angleDeg)
        call SetUnitAnimationByIndex(caster, 0)

        // 前 30 帧（0.6s）原地蓄力，第 31 帧起开始高速翻滚
        if evalCount > 30 then
            if consumed == 0 then
                set enumGroup = AllocationGroup(176)
                set TempUnit  = caster
                call GroupEnumUnitsInArea(enumGroup, curX, curY, 150, Condition(function EarthSpiritIsOwnedStoneFilter))
                if FirstOfGroup(enumGroup) != null then
                    call KillUnit(FirstOfGroup(enumGroup))
                    set consumed = 1
                    call SaveInteger(HY, h, HY_KEY_STONE_CONSUMED, consumed)
                endif
                call DeallocateGroup(enumGroup)
            endif

            if consumed == 1 then
                set speed = speed * 2
            endif

            if homingTarget != null then
                set angleDeg = AngleBetweenUnit(caster, homingTarget)
                call SaveReal(HY, h, HY_KEY_ANGLE, angleDeg * 1.)
            endif

            set nextX = x + .02 * speed * Cos(angleDeg * bj_DEGTORAD)
            set nextY = y + .02 * speed * Sin(angleDeg * bj_DEGTORAD)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, CoordinateX50(nextX))
            call SetUnitY(caster, CoordinateY50(nextY))
            call SaveReal(HY, h, HY_KEY_POS_X, GetUnitX(caster) * 1.)
            call SaveReal(HY, h, HY_KEY_POS_Y, GetUnitY(caster) * 1.)
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
            call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 100)

            set stepDist     = GetDistanceBetween(x, y, GetUnitX(caster), GetUnitY(caster))
            set traveledDist = traveledDist + stepDist
            call SaveReal(HY, h, HY_KEY_TRAVELED_DIST, traveledDist * 1.)

            set enumGroup          = AllocationGroup(177)
            set TempUnit           = caster
            set enumCaster         = caster
            set enumHitGroup       = hitGroup
            set enumLevel          = GetUnitAbilityLevel(caster, ROLLING_BOULDER_ABILITY_ID)
            set enumStoppedHero    = null
            set enumDamage         = 60 + 30 * enumLevel
            set enumStoneConsumed  = consumed
            set enumMagnetizedHero = null

            call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 150, Condition(function FilterLivingEnemyNotMagicImmune))
            call ForGroup(enumGroup, function OnEnumRollCollide)
            call DeallocateGroup(enumGroup)

            if enumMagnetizedHero != null then
                set enumGroup         = AllocationGroup(178)
                set enumStoppedHero   = null
                set enumHomingMinDist = 9999
                call GroupEnumUnitsInArea(enumGroup, GetUnitX(enumMagnetizedHero), GetUnitY(enumMagnetizedHero), 625, Condition(function IsMagnetizedEnemyHeroFilter))
                call DeallocateGroup(enumGroup)
                if enumStoppedHero == null then
                    set finished        = true
                    set enumStoppedHero = enumMagnetizedHero
                else
                    set homingTarget = enumStoppedHero
                    call SaveUnitHandle(HY, h, HY_KEY_HOMING_TARGET, homingTarget)
                endif
            endif
        else
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, x)
            call SetUnitY(caster, y)
        endif

        // C5X 检查单位是否受到眩晕/硬控打断
        if C5X(caster) or GetTriggerEventId() == EVENT_WIDGET_DEATH or finished or (homingTarget == null and (evalCount > 130 or enumHitHero or (consumed == 0 and traveledDist > 800) or (consumed == 1 and traveledDist > 1600))) then
            call KillUnit(dummy)
            call DeallocateGroup(hitGroup)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call SetUnitTimeScale(caster, 1)
            if enumHitHero then
                set nextX = GetUnitX(enumStoppedHero) + 50 * Cos(angleDeg * bj_DEGTORAD)
                set nextY = GetUnitY(enumStoppedHero) + 50 * Sin(angleDeg * bj_DEGTORAD)
                if IsUnitType(caster, UNIT_TYPE_HERO) then
                    call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
                endif
                call SetUnitX(caster, CoordinateX50(nextX))
                call SetUnitY(caster, CoordinateY50(nextY))
                call IssueTargetOrderById(caster, 851983, enumStoppedHero)
            endif
        endif

        set caster       = null
        set trig         = null
        set enumGroup    = null
        set hitGroup     = null
        set dummy        = null
        set homingTarget = null
        return false
    endfunction

    // 公开供 StoneRemnant 的施法监听触发翻滚巨石
    function RollingBoulderOnSpellEffect takes unit caster, unit target returns nothing
        local trigger trig     = CreateTrigger()
        local integer h        = GetHandleId(trig)
        local unit    dummy    = CreateUnit(GetOwningPlayer(caster), ROLLING_BOULDER_DUMMY_ID, GetUnitX(caster), GetUnitY(caster), 0)
        local real    angleDeg = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetSpellTargetX(), GetSpellTargetY())

        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\RollingBoulder.mdx", caster, "origin"))
        call SetUnitTimeScale(caster, 3)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnRollMoveUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(179))
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveReal(HY, h, HY_KEY_POS_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_POS_Y, GetUnitY(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angleDeg * 1.)
        call SaveInteger(HY, h, HY_KEY_STONE_CONSUMED, 0)
        call SaveReal(HY, h, HY_KEY_TRAVELED_DIST, 0.)
        call SaveUnitHandle(HY, h, HY_KEY_HOMING_TARGET, null)

        if target != null and GetUnitTypeId(target) == EARTH_SPIRIT_STONE_UNIT_ID then
            call KillUnit(target)
        endif

        set trig  = null
        set dummy = null
    endfunction

endscope
