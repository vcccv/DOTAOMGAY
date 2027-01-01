scope SwoopDown

    globals
        private constant integer HY_KEY_IS_RETURN = 0
        private constant integer HY_KEY_HAS_PICK = 1
        private constant integer HY_KEY_PICKED_HERO = 1
        private constant integer HY_KEY_LEVEL = 100
        private constant integer HY_KEY_PARAM_A = 137
        private constant integer HY_KEY_START_X = 284
        private constant integer HY_KEY_START_Y = 285
        private constant integer HY_KEY_TARGET_X = 286
        private constant integer HY_KEY_TARGET_Y = 287
        private constant integer HY_KEY_CTRL_X = 288
        private constant integer HY_KEY_CTRL_Y = 289
        private constant integer HY_KEY_CASTER = 290
        private constant integer HY_KEY_BASE_FLY_HEIGHT = 290
        private constant integer HY_KEY_IS_SWOOP_DOWN = 291
        private constant integer HY_KEY_FLY_STEP = 291
        private constant integer HY_KEY_CURVE_ANGLE = 292
    endglobals

    private function OnUpdate takes nothing returns nothing
        local integer h = GetHandleId(GetExpiredTimer())
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real sx = LoadReal(HY, h, HY_KEY_START_X)
        local real sy = LoadReal(HY, h, HY_KEY_START_Y)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real bx = LoadReal(HY, h, HY_KEY_CTRL_X)
        local real by = LoadReal(HY, h, HY_KEY_CTRL_Y)
        local real a = LoadReal(HY, h, HY_KEY_PARAM_A)
        local real b = 1 - a
        local boolean isSwoopDown = LoadBoolean(HY, h, HY_KEY_IS_SWOOP_DOWN)
        local real duration = RMaxBJ(GetDistanceBetween(sx, sy, tx, ty) / 1300, .2)
        local boolean isReturn = LoadBoolean(HY, h, HY_KEY_IS_RETURN)
        local group g = null
        local group targetGroup = null
        local real x = CoordinateX50(sx * a * a + bx * 2 * a * b + tx * b * b)
        local real y = CoordinateY50(sy * a * a + by * 2 * a * b + ty * b * b)
        local unit first = null
        local player casterPlayer = GetOwningPlayer(caster)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real area = 300.
        local real minLife = 99999999.
        local unit picked = null
        call SetUnitFacing(caster, AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), x, y))
        call SetUnitX(caster, x)
        call SetUnitY(caster, y)
        if GetDistanceBetween(x, y, tx, ty) < 50 and not isReturn then
            call SaveBoolean(HY, h, HY_KEY_IS_RETURN, true)
            set g = AllocationGroup(121)
            set targetGroup = AllocationGroup(122)
            call GroupEnumUnitsInRange(g, tx, ty, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(g)
            exitwhen first == null
                call GroupRemoveUnit(g, first)
                if IsUnitInRangeXY(first, tx, ty, area) and IsUnitType(first, UNIT_TYPE_HERO) and not IsUnitIllusion(first) and UnitAlive(first) and IsUnitEnemy(first, casterPlayer) and not IsUnitInvulnerable(first) and not IsUnitWard(first) then
                    call GroupAddUnit(targetGroup, first)
                    if GetWidgetLife(first) < minLife then
                        set minLife = GetWidgetLife(first)
                        set picked = first
                    endif
                endif
            endloop
            if picked != null then
                // 被抓目标只在落地时受伤。携带期间的控制单独配对。
                call GroupRemoveUnit(targetGroup, picked)
                call UnitIncStunCount(picked)
                call SaveBoolean(HY, h, HY_KEY_HAS_PICK, true)
                call SaveUnitHandle(HY, h, HY_KEY_PICKED_HERO, picked)
            endif
            loop
                set first = FirstOfGroup(targetGroup)
            exitwhen first == null
                call GroupRemoveUnit(targetGroup, first)
                call UnitDamageTargetEx(caster, first, 1, level * 50. + 50.)
                call AddTimedEffectToUnit("Abilities\\Spells\\Orc\\Ensnare\\ensnare_AirTarget.mdl", first, "origin", .5)
                call CommonUnitAddStun(first, 1.35, true)
            endloop
            call DeallocateGroup(g)
            call DeallocateGroup(targetGroup)
            set g = null
            set targetGroup = null
        endif
        if LoadBoolean(HY, h, HY_KEY_HAS_PICK) then
            set picked = LoadUnitHandle(HY, h, HY_KEY_PICKED_HERO)
            if UnitAlive(picked) then
                call SetUnitPosition(picked, x, y)
            else
                if picked != null then
                    call UnitDecStunCount(picked)
                endif
                call SaveBoolean(HY, h, HY_KEY_HAS_PICK, false)
            endif
        endif
        if isSwoopDown then
            call SaveReal(HY, h, HY_KEY_PARAM_A, (a - 0.02 / duration) * 1.)
            call SetUnitFlyHeight(caster, GetUnitFlyHeight(caster) + LoadReal(HY, h, HY_KEY_FLY_STEP), 0)
        else
            call SaveReal(HY, h, HY_KEY_PARAM_A, (a + .02 / duration) * 1.)
            call SetUnitFlyHeight(caster, GetUnitFlyHeight(caster) - LoadReal(HY, h, HY_KEY_FLY_STEP), 0)
        endif
        if a < 0 and isSwoopDown then
            call SaveBoolean(HY, h, HY_KEY_IS_SWOOP_DOWN, false)
            call SaveReal(HY, h, HY_KEY_CTRL_X, (sx + 300 * Cos(Atan2(ty - sy, tx - sx) + LoadReal(HY, h, HY_KEY_CURVE_ANGLE))) * 1.)
            call SaveReal(HY, h, HY_KEY_CTRL_Y, (sy + 300 * Sin(Atan2(ty - sy, tx - sx) + LoadReal(HY, h, HY_KEY_CURVE_ANGLE))) * 1.)
        endif
        if a > 1 and not isSwoopDown then
            if LoadBoolean(HY, h, HY_KEY_HAS_PICK) then
                call UnitDecStunCount(picked)
                call UnitDamageTargetEx(caster, picked, 1, 50. + 50. * level)
                call CommonUnitAddStun(picked, 0.75, true)
                call AddTimedEffectToUnit("Abilities\\Spells\\Orc\\Ensnare\\ensnare_AirTarget.mdl", picked, "origin", 1)
                call KillTreeByCircle(GetUnitX(picked), GetUnitY(picked), 200)
            endif
            call SetUnitFlyHeight(caster, LoadReal(HY, h, HY_KEY_BASE_FLY_HEIGHT), 0)
            call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 200)
            call PauseTimer(GetExpiredTimer())
            call FlushChildHashtable(HY, h)
            call DestroyTimer(GetExpiredTimer())
        endif
        set caster = null
        set first = null
        set picked = null
    endfunction

    function SwoopDownOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = CoordinateX50(GetSpellTargetX())
        local real ty = CoordinateY50(GetSpellTargetY())
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local real angle = AngleBetweenXY(sx, sy, tx, ty) * bj_DEGTORAD
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        if GetDistanceBetween(sx, sy, tx, ty) < 300 then
            set tx = CoordinateX50(sx + 300 * Cos(angle))
            set ty = CoordinateY50(sy + 300 * Sin(angle))
        endif
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_START_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_CTRL_X, (sx + 300 * Cos(Atan2(ty - sy, tx - sx) - 45)) * 1.)
        call SaveReal(HY, h, HY_KEY_CTRL_Y, (sy + 300 * Sin(Atan2(ty - sy, tx - sx) - 45)) * 1.)
        call SaveReal(HY, h, HY_KEY_PARAM_A, 1.)
        call SaveReal(HY, h, HY_KEY_CURVE_ANGLE, 45.)
        call SaveBoolean(HY, h, HY_KEY_IS_SWOOP_DOWN, true)
        call SaveReal(HY, h, HY_KEY_BASE_FLY_HEIGHT, GetUnitFlyHeight(caster))
        call SaveReal(HY, h, HY_KEY_FLY_STEP, 1300. / GetDistanceBetween(sx, sy, tx, ty))
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        if not IsUnitModelFlying(caster) then
            call UnitAddPermanentAbility(caster, 'Amrf')
            call UnitRemoveAbility(caster, 'Amrf')
        endif
        call TimerStart(t, .02, true, function OnUpdate)
        set caster = null
        set t = null
    endfunction

endscope
