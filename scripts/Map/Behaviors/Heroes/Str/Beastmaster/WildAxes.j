
scope WildAxes

    globals
        constant integer SKILL_INDEX_WILD_AXES = GetHeroSKillIndexBySlot(HERO_INDEX_BEAST_MASTER, 1)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_HIT_GROUP = 133
        private constant integer HY_KEY_PARAM_T = 137
        private constant integer HY_KEY_START_X = 284
        private constant integer HY_KEY_START_Y = 285
        private constant integer HY_KEY_TARGET_X = 286
        private constant integer HY_KEY_TARGET_Y = 287
        private constant integer HY_KEY_CTRL_X = 288
        private constant integer HY_KEY_CTRL_Y = 289
        private constant integer HY_KEY_AXE_DUMMY = 290
        private constant integer HY_KEY_OUTBOUND = 291
        private constant integer HY_KEY_RETURN_ANGLE = 292
    endglobals

    private function HitAlongAxe takes unit caster, real x, real y, group hitGroup, integer level returns nothing
        local group g = AllocationGroup(129)
        local unit iter
        call KillTreeByCircle(x, y, 150)
        call GroupEnumUnitsInArea(g, x, y, 150, null)
        loop
            set iter = FirstOfGroup(g)
            exitwhen iter == null
            if IsUnitInGroup(iter, hitGroup) == false and IsUnitEnemy(iter, GetOwningPlayer(caster)) then
                if GetUnitAbilityLevel(iter, 'A04R') != 1 and IsUnitDeath(iter) == false and IsUnitType(iter, UNIT_TYPE_STRUCTURE) == false then
                    call GroupAddUnit(hitGroup, iter)
                    call UnitDamageTargetEx(caster, iter, 5, 60 + level * 30)
                    call AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", iter, "overhead")
                endif
            endif
            call GroupRemoveUnit(g, iter)
        endloop
        call DeallocateGroup(g)
        set g = null
        set iter = null
    endfunction

    private function OnAxeTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit axeDummy = LoadUnitHandle(HY, h, HY_KEY_AXE_DUMMY)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real sx = LoadReal(HY, h, HY_KEY_START_X)
        local real sy = LoadReal(HY, h, HY_KEY_START_Y)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real bx = LoadReal(HY, h, HY_KEY_CTRL_X)
        local real by = LoadReal(HY, h, HY_KEY_CTRL_Y)
        local real t = LoadReal(HY, h, HY_KEY_PARAM_T)
        local real invT = 1 - t
        local boolean outbound = LoadBoolean(HY, h, HY_KEY_OUTBOUND)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local real distRatio = RMaxBJ(GetDistanceBetween(sx, sy, tx, ty) / (1300. + GetUnitCastRangeBonus(caster)), .4)
        call SetUnitX(axeDummy, CoordinateX50(sx * t * t + bx * 2 * t * invT + tx * invT * invT))
        call SetUnitY(axeDummy, CoordinateY50(sy * t * t + by * 2 * t * invT + ty * invT * invT))
        call HitAlongAxe(caster, GetUnitX(axeDummy), GetUnitY(axeDummy), hitGroup, LoadInteger(HY, h, HY_KEY_LEVEL))
        if outbound then
            call SaveReal(HY, h, HY_KEY_PARAM_T, (t - 0.02 / distRatio) * 1.)
        else
            call SaveReal(HY, h, HY_KEY_PARAM_T, (t + .02 / distRatio) * 1.)
            call SaveReal(HY, h, HY_KEY_START_X, GetUnitX(caster))
            call SaveReal(HY, h, HY_KEY_START_Y, GetUnitY(caster))
        endif
        if t < 0 and outbound then
            call SaveBoolean(HY, h, HY_KEY_OUTBOUND, false)
            call SaveReal(HY, h, HY_KEY_CTRL_X, (sx + 300 * Cos(Atan2(ty - sy, tx - sx) + LoadReal(HY, h, HY_KEY_RETURN_ANGLE))) * 1.)
            call SaveReal(HY, h, HY_KEY_CTRL_Y, (sy + 300 * Sin(Atan2(ty - sy, tx - sx) + LoadReal(HY, h, HY_KEY_RETURN_ANGLE))) * 1.)
        endif
        if t > 1 and outbound == false then
            call PauseTimer(tm)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call RemoveUnit(axeDummy)
            call DestroyTimer(tm)
        endif
        set tm = null
        set axeDummy = null
        set caster = null
        set hitGroup = null
    endfunction

    // 野性之斧
    function WildAxesOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx
        local real sy
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local unit axe1
        local unit axe2
        local integer h1
        local integer h2
        local timer tm1 = CreateTimer()
        local timer tm2 = CreateTimer()
        local integer level
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set sx = GetUnitX(caster)
        set sy = GetUnitY(caster)
        set axe1 = CreateUnit(GetOwningPlayer(caster), 'e01T', sx, sy, 270.)
        set axe2 = CreateUnit(GetOwningPlayer(caster), 'e01T', sx, sy, 270.)
        if GetSpellTargetUnit() != null then
            set tx = GetUnitX(GetSpellTargetUnit())
            set ty = GetUnitY(GetSpellTargetUnit())
        endif
        call UnitAddPermanentAbility(axe1, 'Amrf')
        call UnitRemoveAbility(axe1, 'Amrf')
        call SetUnitFlyHeight(axe1, 150, 0)
        call UnitAddPermanentAbility(axe2, 'Amrf')
        call UnitRemoveAbility(axe2, 'Amrf')
        call SetUnitFlyHeight(axe2, 150, 0)
        set level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        set h1 = GetHandleId(tm1)
        call SaveUnitHandle(HY, h1, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h1, HY_KEY_AXE_DUMMY, axe1)
        call SaveGroupHandle(HY, h1, HY_KEY_HIT_GROUP, AllocationGroup(130))
        call SaveReal(HY, h1, HY_KEY_START_X, sx * 1.)
        call SaveReal(HY, h1, HY_KEY_START_Y, sy * 1.)
        call SaveReal(HY, h1, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h1, HY_KEY_TARGET_Y, ty * 1.)
        call SaveReal(HY, h1, HY_KEY_CTRL_X, (sx + 300 * Cos(Atan2(ty - sy, tx - sx) + 45)) * 1.)
        call SaveReal(HY, h1, HY_KEY_CTRL_Y, (sy + 300 * Sin(Atan2(ty - sy, tx - sx) + 45)) * 1.)
        call SaveReal(HY, h1, HY_KEY_PARAM_T, 1.)
        call SaveReal(HY, h1, HY_KEY_RETURN_ANGLE, -45.)
        call SaveBoolean(HY, h1, HY_KEY_OUTBOUND, true)
        call SaveInteger(HY, h1, HY_KEY_LEVEL, level)
        set h2 = GetHandleId(tm2)
        call SaveUnitHandle(HY, h2, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h2, HY_KEY_AXE_DUMMY, axe2)
        call SaveGroupHandle(HY, h2, HY_KEY_HIT_GROUP, AllocationGroup(131))
        call SaveReal(HY, h2, HY_KEY_START_X, sx * 1.)
        call SaveReal(HY, h2, HY_KEY_START_Y, sy * 1.)
        call SaveReal(HY, h2, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h2, HY_KEY_TARGET_Y, ty * 1.)
        call SaveReal(HY, h2, HY_KEY_CTRL_X, (sx + 300 * Cos(Atan2(ty - sy, tx - sx) - 45)) * 1.)
        call SaveReal(HY, h2, HY_KEY_CTRL_Y, (sy + 300 * Sin(Atan2(ty - sy, tx - sx) - 45)) * 1.)
        call SaveReal(HY, h2, HY_KEY_PARAM_T, 1.)
        call SaveReal(HY, h2, HY_KEY_RETURN_ANGLE, 45.)
        call SaveBoolean(HY, h2, HY_KEY_OUTBOUND, true)
        call SaveInteger(HY, h2, HY_KEY_LEVEL, level)
        call TimerStart(tm1, .025, true, function OnAxeTick)
        call TimerStart(tm2, .025, true, function OnAxeTick)
        set caster = null
        set axe1 = null
        set axe2 = null
        set tm1 = null
        set tm2 = null
    endfunction

endscope
