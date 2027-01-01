scope Powershot

    //***************************************************************************
    //*
    //*  强力击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_POWER_SHOT = GetHeroSKillIndexBySlot(HERO_INDEX_WINDRANGER, 2)

        private group ArrowHitGroup
        private unit ArrowMissile
        private real ArrowBaseDamage
        private integer ArrowTreesKilled
        private integer ArrowUnitsHit

        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DAMAGE = 20
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_END_X = 47
        private constant integer HY_KEY_END_Y = 48
        private constant integer HY_KEY_TRAVELED = 100
        private constant integer HY_KEY_MAX_DISTANCE = 101
        private constant integer HY_KEY_HIT_GROUP = 187
        private constant integer HY_KEY_TREES_KILLED = 354
        private constant integer HY_KEY_UNITS_HIT = 355
        private constant integer HY_KEY_CAST_TARGET_X = 356
        private constant integer HY_KEY_CAST_TARGET_Y = 357
        private constant integer HY_KEY_CAST_START_TIME = 358
        private constant integer HY_KEY_CHANNEL_ACTIVE = 360
    endglobals

    private function PowershotDamageEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitInGroup(target, ArrowHitGroup) == false and GetUnitAbilityLevel(target, 'Bcyc') == 0 then
            call UnitDamageTargetEx(ArrowMissile, target, 1, (ArrowBaseDamage * 1.) * Pow(0.9, ArrowUnitsHit) * Pow(0.99, ArrowTreesKilled))
            call GroupAddUnit(ArrowHitGroup, target)
            set ArrowUnitsHit = ArrowUnitsHit + 1
        endif

        set target = null
    endfunction

    private function PowershotMissileOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real damage = LoadReal(HY, h, HY_KEY_DAMAGE)
        local integer treesKilled = LoadInteger(HY, h, HY_KEY_TREES_KILLED)
        local integer unitsHit = LoadInteger(HY, h, HY_KEY_UNITS_HIT)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        // ? 似乎不是匀速
        local real speed = 60 * Pow(0.9, unitsHit) * Pow(0.99, treesKilled)
        local real x = CoordinateX50(GetUnitX(missile) + speed * Cos(angle))
        local real y = CoordinateY50(GetUnitY(missile) + speed * Sin(angle))
        local group g = AllocationGroup(295)
        local real radius

        if GetTriggerEvalCount(t) > 2 then
            set radius = 150
        else
            set radius = 75
        endif

        call DestroyEffect(AddSpecialEffect("effects\\Tornado.mdx", x, y))
        set treesKilled = treesKilled + KillTreeByCircle(x, y, 75)
        call SaveInteger(HY, h, HY_KEY_TREES_KILLED, treesKilled)
        set ArrowHitGroup = hitGroup
        set ArrowMissile = missile
        set ArrowBaseDamage = damage
        set ArrowTreesKilled = treesKilled
        set ArrowUnitsHit = unitsHit
        set TempUnit = missile
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterLivingEnemyNotMagicImmune))
        call ForGroup(g, function PowershotDamageEnumUnit)
        call DeallocateGroup(g)
        call SaveInteger(HY, h, HY_KEY_UNITS_HIT, ArrowUnitsHit)
        call SetUnitX(missile, x)
        call SetUnitY(missile, y)
        call SaveReal(HY, h, HY_KEY_TRAVELED, LoadReal(HY, h, HY_KEY_TRAVELED) + speed)
        if LoadReal(HY, h, HY_KEY_TRAVELED) >= LoadReal(HY, h, HY_KEY_MAX_DISTANCE) then
            call KillUnit(missile)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set missile = null
        set hitGroup = null
        set g = null
        return false
    endfunction

    private function LaunchPowerShot takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer casterHandle = GetHandleId(caster)
        local real tx = LoadReal(HY, casterHandle, HY_KEY_CAST_TARGET_X)
        local real ty = LoadReal(HY, casterHandle, HY_KEY_CAST_TARGET_Y)
        local real chargeFactor = RMinBJ(GetGameTime() - LoadReal(HY, casterHandle, HY_KEY_CAST_START_TIME), 1.)
        local real angle = Atan2(ty - GetUnitY(caster), tx - GetUnitX(caster))
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A12K')
        local real damage = (40 + 80 * level) * chargeFactor
        local real dist = 2475. + GetUnitCastRangeBonus(caster)
        local unit missile = CreateUnit(GetOwningPlayer(caster), 'h078', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)

        set tx = GetUnitX(caster) + 2475 * Cos(angle)
        set ty = GetUnitY(caster) + 2475 * Sin(angle)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveReal(HY, h, HY_KEY_END_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_END_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_DAMAGE, damage * 1.)
        call SaveReal(HY, h, HY_KEY_TRAVELED, 0.)
        call SaveReal(HY, h, HY_KEY_MAX_DISTANCE, dist)
        call SaveInteger(HY, h, HY_KEY_TREES_KILLED, 0)
        call SaveInteger(HY, h, HY_KEY_UNITS_HIT, 0)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(296))
        call TriggerRegisterTimerEvent(t, 0.02, true)
        call TriggerAddCondition(t, Condition(function PowershotMissileOnTick))

        set caster = null
        set t = null
        set missile = null
    endfunction

    private function PowershotOnAnimReset takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call SetUnitTimeScale(caster, 1)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set caster = null
        return false
    endfunction

    private function StartPowershotCastAnim takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local integer casterHandle = GetHandleId(caster)
        local location targetLoc = GetSpellTargetLoc()
        local real tx = GetLocationX(targetLoc)
        local real ty = GetLocationY(targetLoc)

        call RemoveLocation(targetLoc)
        call SaveReal(HY, casterHandle, HY_KEY_CAST_TARGET_X, tx * 1.)
        call SaveReal(HY, casterHandle, HY_KEY_CAST_TARGET_Y, ty * 1.)
        call SaveReal(HY, casterHandle, HY_KEY_CAST_START_TIME, GetGameTime() - 0.3)
        call SetUnitTimeScale(caster, 0.75)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(t, 0.75, false)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function PowershotOnAnimReset))

        set t = null
        set caster = null
        set targetLoc = null
    endfunction

    function PowerShotOnSpellCast takes nothing returns nothing
        call SaveBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_CHANNEL_ACTIVE, false)
        call StartPowershotCastAnim()
    endfunction

    private function PowerShotOnEndCast takes nothing returns boolean
        if GetSpellAbilityId() == 'A12K' then
            if LoadBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_CHANNEL_ACTIVE) then
                call LaunchPowerShot()
            endif
        endif
        return false
    endfunction

    function PowerShotOnInitializer takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(t, Condition(function PowerShotOnEndCast))
        set t = null
    endfunction

    function PowerShotOnSpellEffect takes nothing returns nothing
        call SaveBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_CHANNEL_ACTIVE, true)
    endfunction

endscope
