scope RocketFlare

    globals
        private constant integer ROCKET_DUMMY_ID = 'h03Y'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48
        private constant integer HY_KEY_CUR_X = 189
        private constant integer HY_KEY_CUR_Y = 190
        private constant integer HY_KEY_START_X = 191
        private constant integer HY_KEY_START_Y = 192

        private unit enumCaster = null
        private real enumDamage = 0.
    endglobals

    private function OnEnumDamageTarget takes nothing returns nothing
        if IsUnitCourier(GetEnumUnit()) == false then
            call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumDamage)
        endif
    endfunction

    private function DetonateRocketFlare takes unit caster, real x, real y, integer level returns nothing
        local real fxX
        local real fxY
        local group g = AllocationGroup(145)
        local real damage = 40 + 40 * level

        set TempUnit = caster
        set enumCaster = caster
        set enumDamage = damage
        call GroupEnumUnitsInArea(g, x, y, 575, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OnEnumDamageTarget)
        call DeallocateGroup(g)

        set fxX = x
        set fxY = y
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
        set fxX = x + 200
        set fxY = y + 200
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
        set fxX = x + 200
        set fxY = y - 200
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
        set fxX = x - 200
        set fxY = y + 200
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
        set fxX = x - 200
        set fxY = y - 200
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FlyingMachine\\FlyingMachineImpact.mdl", fxX, fxY))
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 10, x, y, 600)

        set enumCaster = null
        set g = null
    endfunction

    private function OnMissileTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real sx = LoadReal(HY, h, HY_KEY_CUR_X)
        local real sy = LoadReal(HY, h, HY_KEY_CUR_Y)
        local real nextX = CoordinateX50(sx + 44 * Cos(angle))
        local real nextY = CoordinateY50(sy + 44 * Sin(angle))
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        call SetUnitX(missile, nextX)
        call SetUnitY(missile, nextY)
        call SaveReal(HY, h, HY_KEY_CUR_X, nextX * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, nextY * 1.)
        if GetDistanceBetween(tx, ty, nextX, nextY) <= 35 then
            call KillUnit(missile)
            set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
            call DetonateRocketFlare(caster, nextX, nextY, level)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set missile = null
        return false
    endfunction

    function RocketFlareOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx = CoordinateX50(GetUnitX(caster))
        local real sy = CoordinateY50(GetUnitY(caster))
        local real tx = CoordinateX50(GetSpellTargetX())
        local real ty = CoordinateY50(GetSpellTargetY())
        local real angle = Atan2(ty - sy, tx - sx)
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit missile = CreateUnit(GetOwningPlayer(caster), ROCKET_DUMMY_ID, sx, sy, angle * bj_RADTODEG)

        call SetUnitFacing(missile, angle * bj_RADTODEG)
        call SetUnitPathing(missile, false)
        call UnitAddPermanentAbility(missile, 'Aloc')
        call ShowUnit(missile, false)
        call UnitRemoveAbility(missile, 'Aloc')
        call ShowUnit(missile, true)
        call SaveReal(HY, h, HY_KEY_START_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call TriggerRegisterTimerEvent(t, .025, true)
        call TriggerAddCondition(t, Condition(function OnMissileTick))

        set caster = null
        set t = null
        set missile = null
    endfunction

endscope
