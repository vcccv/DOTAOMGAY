scope Earthbind

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48

        private unit enumMissile
        private integer enumLevel
    endglobals

    private function IsValidTarget takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumMissile)) and IsUnitMagicImmune(GetFilterUnit()) == false and (IsUnitCloaked(GetFilterUnit()) == false or IsUnitVisible(GetFilterUnit(), GetOwningPlayer(enumMissile))) and IsAliveNotStrucNotWard(GetFilterUnit()) and GetFilterUnit() != Roshan
    endfunction

    private function OnEnumEnsnare takes nothing returns nothing
        local unit dummyCaster = CreateUnit(GetOwningPlayer(enumMissile), 'e00E', GetUnitX(GetEnumUnit()), GetUnitY(GetEnumUnit()), 0)
        call UnitAddPermanentAbility(dummyCaster, 'A0NC')
        call SetUnitAbilityLevel(dummyCaster, 'A0NC', enumLevel)
        call B0R(dummyCaster, GetEnumUnit(), 852106)
        if UnitHasSpellShield(GetEnumUnit()) == false then
            call UnitDamageTargetEx(enumMissile, GetEnumUnit(), 1, 75 + 25 * enumLevel)
        endif
        set dummyCaster = null
    endfunction

    private function DetonateNet takes unit missileDummy, real x, real y, integer level returns nothing
        local group g = AllocationGroup(352)
        set enumMissile = missileDummy
        set TempUnit = missileDummy
        call GroupEnumUnitsInArea(g, x, y, 300, Condition(function IsValidTarget))
        set enumLevel = level
        call ForGroup(g, function OnEnumEnsnare)
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function OnMoveUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit missileDummy = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real nextX = GetUnitX(missileDummy) + 30 * Cos(angle)
        local real nextY = GetUnitY(missileDummy) + 30 * Sin(angle)
        if (nextX - tx) * (nextX - tx) + (nextY - ty) * (nextY - ty) < 1200 then
            call SetUnitX(missileDummy, tx)
            call SetUnitY(missileDummy, ty)
            call DetonateNet(missileDummy, tx, ty, LoadInteger(HY, h, HY_KEY_LEVEL))
            call PauseTimer(tm)
            call FlushChildHashtable(HY, h)
            call KillUnit(missileDummy)
            call DestroyTimer(tm)
        else
            call SetUnitX(missileDummy, nextX)
            call SetUnitY(missileDummy, nextY)
        endif
        set tm = null
        set missileDummy = null
    endfunction

    function EarthbindOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real tx = CoordinateX50(GetSpellTargetX())
        local real ty = CoordinateY50(GetSpellTargetY())
        local real sx = CoordinateX50(GetUnitX(caster))
        local real sy = CoordinateY50(GetUnitY(caster))
        local unit missileDummy = CreateUnit(GetOwningPlayer(caster), 'h00C', sx, sy, 0)
        local real angle = Atan2(ty - sy, tx - sx)
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call SetUnitScale(missileDummy, 2, 2, 2)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missileDummy)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TimerStart(tm, .035, true, function OnMoveUpdate)
        set caster = null
        set missileDummy = null
        set tm = null
    endfunction

endscope
