
scope EarthSplitter

    globals
        constant integer SKILL_INDEX_EARTH_SPLITTER = GetHeroSKillIndexBySlot(HERO_INDEX_TAUREN_CHIEFTAIN, 4)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_HAS_SCEPTER = 2
        private constant integer HY_KEY_START_X_ALT = 6
        private constant integer HY_KEY_START_Y_ALT = 7
        private constant integer HY_KEY_MAX_COUNT = 10
        private constant integer HY_KEY_ADVANCE_ANGLE = 137
        private constant integer HY_KEY_ORIGIN_X = 282
        private constant integer HY_KEY_ORIGIN_Y = 283
        private constant integer HY_KEY_CRACK_ANGLE = 341
    endglobals

    private function OnCrackDetonate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x0 = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real y0 = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local real a0 = LoadReal(HY, h, HY_KEY_CRACK_ANGLE)
        local integer i = 0
        local real x
        local real y
        local group g = AllocationGroup(271)
        local group targGroup = AllocationGroup(272)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        local unit first
        local player casterPlayer = GetOwningPlayer(caster)
        local unit dummy
        local real damage
        local real x1
        local real y1
        local real x2
        local real y2
        local real x3
        local real y3
        local real projT
        local real x4
        local real y4
        local integer upgradeLevel
        local real area = 315.
        local integer maxCount = LoadInteger(HY, h, HY_KEY_MAX_COUNT)

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set dummy = CreateUnit(casterPlayer, 'e00E', x0, y0, 0)
        call UnitAddPermanentAbility(dummy, 'A43M')
        call SetUnitAbilityLevel(dummy, 'A43M', level)
        if hasScepter then
            set upgradeLevel = level
        else
            set upgradeLevel = 0
        endif
        loop
            exitwhen i > maxCount
            set x = x0 + i * 200 * Cos(a0)
            set y = y0 + i * 200 * Sin(a0)
            call CreateTimedPointEffect("Abilities\\Spells\\Orc\\EarthQuake\\EarthQuakeTarget.mdl", x, y, 1.6)
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", x, y - 250))
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", x, y))
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", x + 250, y))
            call KillTreeByCircle(x, y, 300)

            call GroupEnumUnitsInRange(g, x, y, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call GroupRemoveUnit(g, first)

                if IsUnitInRangeXY(first, x, y, area) and IsAliveNotStrucNotWard(first) and IsUnitEnemy(first, casterPlayer) then
                    call GroupAddUnit(targGroup, first)
                endif
            endloop

            call GroupClear(g)
            set i = i + 1
        endloop

        set x1 = x0
        set y1 = y0
        set x2 = x
        set y2 = y

        loop
            set first = FirstOfGroup(targGroup)
            exitwhen first == null
            call GroupRemoveUnit(targGroup, first)

            set x3 = GetUnitX(first)
            set y3 = GetUnitY(first)
            set projT = ((x3 - x1) * (x2 - x1) + (y3 - y1) * (y2 - y1)) / ((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2))
            set x4 = x1 + projT * (x2 - x1)
            set y4 = y1 + projT * (y2 - y1)
            set damage = GetUnitState(first, UNIT_STATE_MAX_LIFE) * .35 / 2
            if IsUnitType(first, UNIT_TYPE_HERO) then
                call SetUnitPosition(first, x4, y4)
            else
                call SetUnitX(first, x4)
                call SetUnitY(first, y4)
            endif
            call U1V(dummy, 852095, first)
            call UnitDamageTargetEx(caster, first, 1, damage)
            call UnitDamageTargetEx(caster, first, 2, damage)
            if upgradeLevel > 0 and IsUnitDeath(first) == false then
                call UnitAddAbilityToTimed(first, 'A43L', 1, upgradeLevel + 3., 0)
                call UnitAddAbilityToTimed(first, 'A44E', 1, upgradeLevel + 3., 0)
            endif
        endloop

        call DeallocateGroup(targGroup)
        call DeallocateGroup(g)
        set trig = null
        set caster = null
        set casterPlayer = null
        set dummy = null
        set first = null
        set g = null
        set targGroup = null
        return false
    endfunction

    private function OnCrackAdvance takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ADVANCE_ANGLE)
        local real x0 = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real y0 = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local real a0
        local real fxLeftX
        local real fxLeftY
        local real fxRightX
        local real fxRightY
        local real fxBackLeftX
        local real fxBackLeftY
        local real fxBackRightX
        local real fxBackRightY
        local real x
        local real y
        local integer level
        local ubersplat splat
        local integer count = GetTriggerEvalCount(trig)
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        local integer maxCount = LoadInteger(HY, h, HY_KEY_MAX_COUNT)
        set x = x0 + 200 * count * Cos(angle)
        set y = y0 + 200 * count * Sin(angle)
        set splat = CreateUbersplat(x, y, "THNE", 255, 255, 255, 255, false, false)
        call SetUbersplatRenderAlways(splat, true)
        set fxLeftX = x + 250 * Cos(bj_DEGTORAD * (angle * bj_RADTODEG - 45))
        set fxLeftY = y + 250 * Sin(bj_DEGTORAD * (angle * bj_RADTODEG - 45))
        set fxRightX = x + 250 * Cos(bj_DEGTORAD * (angle * bj_RADTODEG + 45))
        set fxRightY = y + 250 * Sin(bj_DEGTORAD * (angle * bj_RADTODEG + 45))
        set fxBackLeftX = x - 125 * Cos(bj_DEGTORAD * (angle * bj_RADTODEG - 45))
        set fxBackLeftY = y - 125 * Sin(bj_DEGTORAD * (angle * bj_RADTODEG - 45))
        set fxBackRightX = x - 125 * Cos(bj_DEGTORAD * (angle * bj_RADTODEG + 45))
        set fxBackRightY = y - 125 * Sin(bj_DEGTORAD * (angle * bj_RADTODEG + 45))
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 4, x, y, 500)
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", fxLeftX, fxLeftY))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", fxRightX, fxRightY))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", fxBackLeftX, fxBackLeftY))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", fxBackRightX, fxBackRightY))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", x, y))
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", x, y))
        if GetTriggerEvalCount(trig) > maxCount then
            set x0 = LoadReal(HY, h, HY_KEY_ORIGIN_X)
            set y0 = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
            set a0 = LoadReal(HY, h, HY_KEY_CRACK_ANGLE)
            set level = LoadInteger(HY, h, HY_KEY_LEVEL)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .5, false)
            call TriggerAddCondition(trig, Condition(function OnCrackDetonate))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            call SaveInteger(HY, h, HY_KEY_MAX_COUNT, maxCount)
            call SaveReal(HY, h, HY_KEY_ORIGIN_X, x0 * 1.)
            call SaveReal(HY, h, HY_KEY_ORIGIN_Y, y0 * 1.)
            call SaveReal(HY, h, HY_KEY_CRACK_ANGLE, a0 * 1.)
        endif
        set trig = null
        set caster = null
        set splat = null
        return false
    endfunction

    // 裂地沟壑
    function EarthSplitterOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real angle = Atan2(y - GetUnitY(caster), x - GetUnitX(caster))
        local boolean hasScepter = GetSpellAbilityId() == 'A43J'
        // 延伸节点从 1 开始，塌陷节点从 0 开始，两段都按每 200 距离增加一段。
        local integer maxCount = 11 + R2I(GetUnitCastRangeBonus(caster) / 200.)
        if hasScepter then
            call TriggerRegisterTimerEvent(trig, .08, true)
        else
            call TriggerRegisterTimerEvent(trig, .22, true)
        endif
        call TriggerAddCondition(trig, Condition(function OnCrackAdvance))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_START_X_ALT, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y_ALT, GetUnitY(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_ADVANCE_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, GetUnitY(caster) * 1.)
        call SaveReal(HY, h, HY_KEY_CRACK_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_MAX_COUNT, maxCount)
        set trig = null
        set caster = null
    endfunction

endscope
