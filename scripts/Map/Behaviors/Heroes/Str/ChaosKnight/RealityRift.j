scope RealityRift

    //***************************************************************************
    //*
    //*  实相裂隙
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_REALITY_RIFT = GetHeroSKillIndexBySlot(HERO_INDEX_CHAOS_KNIGHT, 2)

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_CAST_UNIT = 14

        private real riftX
        private real riftY
        private unit riftCaster
        private unit riftTarget
    endglobals

    private function PullIllusionFilter takes nothing returns boolean
        local unit iter = GetFilterUnit()

        if GetUnitTypeId(iter) == GetUnitTypeId(riftCaster) and GetOwningPlayer(iter) == GetOwningPlayer(riftCaster) and IsUnitIllusion(iter) then
            call SetUnitX(iter, riftX)
            call SetUnitY(iter, riftY)
            call IssueTargetOrderById(iter, 851983, riftTarget)
        endif

        set iter = null
        return false
    endfunction

    private function ApplyRift takes unit caster, unit target, integer level returns nothing
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real angle = AngleBetweenXY(sx, sy, tx, ty)
        local real totalDist = GetDistanceBetween(sx, sy, tx, ty)
        local real dist = GetRandomReal(totalDist * .3, totalDist * .8)
        local real destX = sx + dist * Cos(angle * bj_DEGTORAD)
        local real destY = sy + dist * Sin(angle * bj_DEGTORAD)
        local unit fxDummy = CreateUnit(GetOwningPlayer(caster), 'h06J', destX, destY, 0)
        local group g

        call SetUnitX(caster, destX)
        call SetUnitY(caster, destY)
        call SetUnitFacing(caster, -angle)
        call PlaySoundOnUnitBJ(snd_RealityRift, 100, target)

        if target != Roshan then
            call UnitAddAbilityToTimed(caster, 'A3K9', level, 1.2, 0)
            set destX = sx + (dist - 25) * Cos(angle * bj_DEGTORAD)
            set destY = sy + (dist - 25) * Sin(angle * bj_DEGTORAD)
            // 共享跨技能短暂无视碰撞标记
            call StartTimedUnitFlag(target, 4405, 1)
            call SetUnitX(target, destX)
            call SetUnitY(target, destY)
            call SetUnitFacing(target, angle)
            call IssueTargetOrderById(caster, 851983, target)

            set g = AllocationGroup(313)
            set riftX = destX
            set riftY = destY
            set riftCaster = caster
            set riftTarget = target
            call GroupEnumUnitsInArea(g, sx, sy, 1400, Condition(function PullIllusionFilter))
            call DeallocateGroup(g)
            call KillUnit(CreateUnit(GetOwningPlayer(caster), 'h06J', destX, destY, 0))
        endif

        call KillUnit(fxDummy)
        set fxDummy = null
        set g = null
    endfunction

    private function OnApplyTimer takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = GetUnitAbilityLevel(caster, 'A0RW')

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if UnitHasSpellShield(target) == false then
            call ApplyRift(caster, target, level)
        endif

        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)

        set tm = null
        set caster = null
        set target = null
    endfunction

    function RealityRiftOnSpellEffect takes nothing returns nothing
        local timer tm = null
        local integer h

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
            call TimerStart(tm, 0, false, function OnApplyTimer)
            set tm = null
        endif
    endfunction

    private function OnCastEffectExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CAST_UNIT)
        local unit fxDummy = CreateUnit(GetOwningPlayer(caster), 'h06J', GetUnitX(caster), GetUnitY(caster), 0)

        call PlaySoundOnUnitBJ(snd_RealityRift, 100, caster)
        call KillUnit(fxDummy)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set fxDummy = null
        set trig = null
        set caster = null
        return false
    endfunction

    function RealityRiftOnSpellCast takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerAddCondition(trig, Condition(function OnCastEffectExpired))
        call TriggerRegisterTimerEvent(trig, .3, false)
        call SaveUnitHandle(HY, h, HY_KEY_CAST_UNIT, GetTriggerUnit())

        set trig = null
    endfunction

endscope
