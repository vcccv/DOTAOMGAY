scope IceShards

    //***************************************************************************
    //*
    //*  寒冰片
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ICE_SHARDS = GetHeroSKillIndexBySlot(HERO_INDEX_TUSKARR, 1)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_HIT_GROUP = 133
        private constant integer HY_KEY_DEST_X = 683
        private constant integer HY_KEY_DEST_Y = 684

        private unit enumCaster
        private integer enumLevel
        private group enumHitGroup
    endglobals

    private function CreateIceBarrier takes real sx, real sy, real angleDeg returns nothing
        local real centerX = sx + 50 * Cos(angleDeg * bj_DEGTORAD)
        local real centerY = sy + 50 * Sin(angleDeg * bj_DEGTORAD)
        local real shardAngle
        local real x
        local real y

        set shardAngle = angleDeg
        set x = centerX + 200 * Cos(shardAngle * bj_DEGTORAD)
        set y = centerY + 200 * Sin(shardAngle * bj_DEGTORAD)
        call RemoveDestructableTimed(CreateDestructable('B006', x, y, -1 * shardAngle, .6, 1), 7)
        call KillTreeByCircle(x, y, 300)

        set shardAngle = angleDeg - 40
        set x = centerX + 200 * Cos(shardAngle * bj_DEGTORAD)
        set y = centerY + 200 * Sin(shardAngle * bj_DEGTORAD)
        call RemoveDestructableTimed(CreateDestructable('B006', x, y, -1 * shardAngle, .6, 1), 7)
        call KillTreeByCircle(x, y, 300)

        set shardAngle = angleDeg - 80
        set x = centerX + 200 * Cos(shardAngle * bj_DEGTORAD)
        set y = centerY + 200 * Sin(shardAngle * bj_DEGTORAD)
        call RemoveDestructableTimed(CreateDestructable('B006', x, y, -1 * shardAngle, .6, 1), 7)
        call KillTreeByCircle(x, y, 300)

        set shardAngle = angleDeg + 40
        set x = centerX + 200 * Cos(shardAngle * bj_DEGTORAD)
        set y = centerY + 200 * Sin(shardAngle * bj_DEGTORAD)
        call RemoveDestructableTimed(CreateDestructable('B006', x, y, -1 * shardAngle, .6, 1), 7)
        call KillTreeByCircle(x, y, 300)

        set shardAngle = angleDeg + 80
        set x = centerX + 200 * Cos(shardAngle * bj_DEGTORAD)
        set y = centerY + 200 * Sin(shardAngle * bj_DEGTORAD)
        call RemoveDestructableTimed(CreateDestructable('B006', x, y, -1 * shardAngle, .6, 1), 7)
        call KillTreeByCircle(x, y, 300)
    endfunction

    private function OnHitEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitInGroup(target, enumHitGroup) == false then
            call GroupAddUnit(enumHitGroup, target)
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\ChainFreeze_F6.mdx", target, "chest"))
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\FrostWyrmMissile\\FrostWyrmMissile.mdl", target, "chest"))
            call UnitDamageTargetEx(enumCaster, target, 1, enumLevel * 70)
        endif
        set target = null
    endfunction

    private function OnMoveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit missileDummy = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real destX = LoadReal(HY, h, HY_KEY_DEST_X)
        local real destY = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real sx = GetUnitX(missileDummy)
        local real sy = GetUnitY(missileDummy)
        local real rad = Atan2(destY - sy, destX - sx)
        local real nx = sx + 22 * Cos(rad)
        local real ny = sy + 22 * Sin(rad)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g = AllocationGroup(450)

        set TempUnit = caster
        set enumCaster = caster
        set enumHitGroup = hitGroup
        set enumLevel = level
        call GroupEnumUnitsInArea(g, nx, ny, 200, Condition(function FilterLivingEnemyNotMagicImmune))
        call ForGroup(g, function OnHitEnum)
        call DeallocateGroup(g)

        call SetUnitPosition(missileDummy, nx, ny)
        if GetDistanceBetween(nx, ny, destX, destY) < 40 then
            call KillUnit(missileDummy)
            call SetUnitPathing(missileDummy, true)
            call CreateIceBarrier(nx, ny, rad * bj_RADTODEG)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set caster = null
        set trig = null
        set missileDummy = null
        set hitGroup = null
        set g = null
        return false
    endfunction

    function IceShardsOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local unit missileDummy = CreateUnit(GetOwningPlayer(caster), 'h0CS', sx, sy, 0)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real rad = Atan2(ty - sy, tx - sx)
        local real destX = CoordinateX50(tx)
        local real destY = CoordinateY50(ty)

        call SetUnitFacing(missileDummy, rad * bj_RADTODEG)
        call SetUnitPathing(missileDummy, false)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnMoveUpdate))

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DEST_X, destX * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, destY * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, rad * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missileDummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(451))

        set caster = null
        set missileDummy = null
        set trig = null
    endfunction

endscope
