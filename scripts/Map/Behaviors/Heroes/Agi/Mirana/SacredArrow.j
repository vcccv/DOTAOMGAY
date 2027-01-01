
scope SacredArrow

    globals
        constant integer SKILL_INDEX_SACRED_ARROW = GetHeroSKillIndexBySlot(HERO_INDEX_MIRANA, 2)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_ARROW_DUMMY = 45
        private constant integer HY_KEY_END_X = 47
        private constant integer HY_KEY_END_Y = 48
        private constant integer HY_KEY_START_X = 191
        private constant integer HY_KEY_START_Y = 192

        private unit enumCaster = null
    endglobals

    private function IsValidTargetFilter takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumCaster)) and not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitDummy(GetFilterUnit())
    endfunction

    private function CalcStunDuration takes integer tier returns real
        if tier <= 1 then
            return .01
        elseif tier == 2 then
            return .6
        elseif tier == 3 then
            return 1.1
        elseif tier == 4 then
            return 1.7
        elseif tier == 5 then
            return 2.2
        elseif tier == 6 then
            return 2.8
        elseif tier == 7 then
            return 3.3
        elseif tier == 8 then
            return 3.9
        elseif tier == 9 then
            return 4.4
        else
            return 5.
        endif
        return .0
    endfunction

    private function ShowStunTextTag takes unit caster, unit target, integer tier returns nothing
        local texttag tt = CreateTextTag()
        local string label = ""
        if GetHandleId(tt) < 1 then
            call DestroyTextTag(tt)
        else
            set label = R2SW(CalcStunDuration(tier), 1, 1)
            call SetTextTagText(tt, label, .03)
            call SetTextTagPosUnit(tt, target, 0)
            call SetTextTagColorBJ(tt, 150, 75, 255, 15)
            call SetTextTagVelocity(tt, 0, .035)
            call SetTextTagFadepoint(tt, 3)
            call SetTextTagLifespan(tt, RMinBJ(1., tier / 2))
            call SetTextTagPermanent(tt, false)
            call SetTextTagVisibility(tt, IsUnitAlly(caster, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))
        endif
        set tt = null
    endfunction

    private function OnArrowFlyTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit arrowDummy = LoadUnitHandle(HY, h, HY_KEY_ARROW_DUMMY)
        local real endX = LoadReal(HY, h, HY_KEY_END_X)
        local real endY = LoadReal(HY, h, HY_KEY_END_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real curX = GetUnitX(arrowDummy)
        local real curY = GetUnitY(arrowDummy)
        local real nx = CoordinateX50(curX + 30 * Cos(angle))
        local real ny = CoordinateY50(curY + 30 * Sin(angle))
        local group g = AllocationGroup(223)
        local unit target
        local integer tier = 0
        local player casterPlayer = GetOwningPlayer(caster)
        call SetUnitX(arrowDummy, nx)
        call SetUnitY(arrowDummy, ny)
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, nx, ny, 140, Condition(function IsValidTargetFilter))
        set target = FirstOfGroup(g)
        call DeallocateGroup(g)
        if target != null then
            if IsUnitType(target, UNIT_TYPE_HERO) then
                call SaveInteger(OtherHashTable, GetHandleId(casterPlayer), 'ARRH', LoadInteger(OtherHashTable, GetHandleId(casterPlayer), 'ARRH') + 1)
                call StoreDrCacheData("AA_Hits" + I2S(GetPlayerId(casterPlayer)), LoadInteger(OtherHashTable, GetHandleId(casterPlayer), 'ARRH'))
            endif
            set tier = IMinBJ(R2I(GetDistanceBetween(LoadReal(HY, h, HY_KEY_START_X), LoadReal(HY, h, HY_KEY_START_Y), curX, curY) / 150), 10)
            call CommonUnitAddStun(target, CalcStunDuration(tier), false)
            call UnitDamageTargetEx(caster, target, 1, 90 * LoadInteger(HY, h, HY_KEY_LEVEL) - 40 + tier * 14)
            call ShowStunTextTag(caster, target, tier)
            call KillUnit(arrowDummy)
            call DestroyTimerAndFlushHT_HY(tm)
        elseif (nx - endX) * (nx - endX) + (ny - endY) * (ny - endY) < 1600 then
            call KillUnit(arrowDummy)
            call DestroyTimerAndFlushHT_HY(tm)
        endif
        set tm = null
        set caster = null
        set arrowDummy = null
        set g = null
        set target = null
        set casterPlayer = null
    endfunction

    // 月神之箭
    function SacredArrowOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx = CoordinateX50(GetUnitX(caster))
        local real sy = CoordinateY50(GetUnitY(caster))
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle = Atan2(ty - sy, tx - sx)
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local player casterPlayer = GetOwningPlayer(caster)
        local unit arrowDummy = CreateUnit(casterPlayer, 'h005', sx, sy, angle * bj_RADTODEG)
        call SaveInteger(OtherHashTable, GetHandleId(casterPlayer), 'ARRS', LoadInteger(OtherHashTable, GetHandleId(casterPlayer), 'ARRS') + 1)
        call StoreDrCacheData("AA_Total" + I2S(GetPlayerId(casterPlayer)), LoadInteger(OtherHashTable, GetHandleId(casterPlayer), 'ARRS'))
        call SetUnitFacing(arrowDummy, angle * bj_RADTODEG)
        set tx = CoordinateX50(sx + 3000 * Cos(angle))
        set ty = CoordinateY50(sy + 3000 * Sin(angle))
        call SaveReal(HY, h, HY_KEY_START_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_END_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_END_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A0L8'))
        call SaveUnitHandle(HY, h, HY_KEY_ARROW_DUMMY, arrowDummy)
        call TimerStart(tm, .035, true, function OnArrowFlyTick)
        set caster = null
        set tm = null
        set arrowDummy = null
        set casterPlayer = null
    endfunction

endscope
