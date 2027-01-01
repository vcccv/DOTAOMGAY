scope Relocate

    //***************************************************************************
    //*
    //*  降临
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_RELOCATE = GetHeroSKillIndexBySlot(HERO_INDEX_GUARDIAN_WISP, 4)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_FOG = 42
        private constant integer HY_KEY_DEST_X = 47
        private constant integer HY_KEY_DEST_Y = 48
        private constant integer HY_KEY_ORIG_X = 189
        private constant integer HY_KEY_ORIG_Y = 190

        private region sentinelFountainRegion
        private region scourgeFountainRegion
    endglobals

    private function IsPathableTarget takes unit caster, real x, real y returns boolean
        local player casterPlayer = GetOwningPlayer(caster)
        local unit dummy = CreateUnit(casterPlayer, 'e02Q', GetUnitX(caster), GetUnitY(caster), 0)
        local boolean ok

        call UnitAddPermanentAbility(dummy, 'A1V4')
        set ok = IssuePointOrderById(dummy, 852525, x, y)
        call KillUnit(dummy)
        set dummy = null
        set casterPlayer = null
        return ok
    endfunction

    private function ShowCountdownText takes string text, unit target returns nothing
        local texttag tag = CreateTextTag()

        call SetTextTagText(tag, text, .033)
        call SetTextTagPosUnit(tag, target, 64)
        call SetTextTagColor(tag, 0, 50, 255, 255)
        call SetTextTagVelocity(tag, 0, .0355)
        call SetTextTagFadepoint(tag, .15)
        call SetTextTagPermanent(tag, false)
        call SetTextTagLifespan(tag, .85)
        call SetTextTagVisibility(tag, IsPlayerAlly(LocalPlayer, GetOwningPlayer(target)))
        set tag = null
    endfunction

    private function OnCountdownTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer count = GetTriggerEvalCount(trig)

        if IsUnitDeath(caster) == false and count < 12 then
            call ShowCountdownText(I2S(12 - count), caster)
        endif
        if count == 12 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set caster = null
        return false
    endfunction

    private function OnReturnTimer takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        // 共享闪电之链连线目标 652
        local unit tethered = LoadUnitHandle(HY, GetHandleId(caster), 652)
        local real tx = LoadReal(HY, h, HY_KEY_DEST_X)
        local real ty = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real sx = LoadReal(HY, h, HY_KEY_ORIG_X)
        local real sy = LoadReal(HY, h, HY_KEY_ORIG_Y)
        local fogmodifier fm = LoadFogModifierHandle(HY, h, HY_KEY_FOG)
        local string fxPath

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            // 共享降临进行中标记 4294
            call SaveInteger(HY, GetHandleId(caster), 4294, 2)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FogModifierStop(fm)
            call DestroyFogModifier(fm)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call KillTreeByCircle(tx, ty, 250)
            call KillTreeByCircle(sx, sy, 250)
            set fxPath = "Objects\\Spawnmodels\\NightElf\\NECancelDeath\\NECancelDeath.mdl"
            if GetTriggerEvalCount(trig) == 1 then
                if IsUnitDeath(caster) == false then
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(caster), GetUnitY(caster)))
                    call SetUnitPosition(caster, tx, ty)
                    call PanCameraToTimedForPlayer(GetOwningPlayer(caster), tx, ty, 0)
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(caster), GetUnitY(caster)))
                endif
                if tethered != null and IsUnitDeath(tethered) == false and GetOwningPlayer(tethered) != SentinelPlayers[0] and GetOwningPlayer(tethered) != ScourgePlayers[0] and LoadBoolean(HY, GetHandleId(GetOwningPlayer(tethered)), 139) == false then
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(tethered), GetUnitY(tethered)))
                    call StartTimedUnitFlag(tethered, 4402, 1)
                    call SetUnitPosition(tethered, tx, ty)
                    if IsUnitType(tethered, UNIT_TYPE_HERO) and IsUnitDeath(tethered) == false then
                        call PanCameraToTimedForPlayer(GetOwningPlayer(tethered), tx, ty, 0)
                    endif
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(tethered), GetUnitY(tethered)))
                endif
            else
                if IsUnitDeath(caster) == false then
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(caster), GetUnitY(caster)))
                    call SetUnitPosition(caster, sx, sy)
                    call PanCameraToTimedForPlayer(GetOwningPlayer(caster), sx, sy, 0)
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(caster), GetUnitY(caster)))
                endif
                if tethered != null and IsUnitDeath(tethered) == false and GetOwningPlayer(tethered) != SentinelPlayers[0] and GetOwningPlayer(tethered) != ScourgePlayers[0] and LoadBoolean(HY, GetHandleId(GetOwningPlayer(tethered)), 139) == false then
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(tethered), GetUnitY(tethered)))
                    call StartTimedUnitFlag(tethered, 4402, 1)
                    call SetUnitPosition(tethered, sx, sy)
                    if IsUnitType(tethered, UNIT_TYPE_HERO) and IsUnitDeath(tethered) == false then
                        call PanCameraToTimedForPlayer(GetOwningPlayer(tethered), sx, sy, 0)
                    endif
                    call DestroyEffect(AddSpecialEffect(fxPath, GetUnitX(tethered), GetUnitY(tethered)))
                endif
                call SaveInteger(HY, GetHandleId(caster), 4294, 2)
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
                call FogModifierStop(fm)
                call DestroyFogModifier(fm)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        endif

        set trig = null
        set caster = null
        set tethered = null
        set fm = null
        return false
    endfunction

    private function OnDelayUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real tx = LoadReal(HY, h, HY_KEY_DEST_X)
        local real ty = LoadReal(HY, h, HY_KEY_DEST_Y)
        local fogmodifier fm = null
        local integer level = GetUnitAbilityLevel(caster, 'A1TB') + GetUnitAbilityLevel(caster, 'A3FQ')
        local trigger retTrig
        local integer retH
        local trigger cdTrig
        local integer cdH

        if C5X(caster) or C4X(caster) or IsUnitDeath(caster) then
            call SaveInteger(HY, GetHandleId(caster), 4294, 2)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEvalCount(trig) == (2.75 - 0.25 * level) / .05 then
            call FogModifierStart(fm)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)

            set retTrig = CreateTrigger()
            set retH = GetHandleId(retTrig)
            call SaveUnitHandle(HY, retH, HY_KEY_CASTER, caster)
            call TriggerRegisterTimerEvent(retTrig, .01, false)
            call TriggerRegisterTimerEvent(retTrig, 12, false)
            call TriggerRegisterDeathEvent(retTrig, caster)
            call TriggerAddCondition(retTrig, Condition(function OnReturnTimer))
            call SaveReal(HY, retH, HY_KEY_ORIG_X, GetUnitX(caster) * 1.)
            call SaveReal(HY, retH, HY_KEY_ORIG_Y, GetUnitY(caster) * 1.)
            call SaveReal(HY, retH, HY_KEY_DEST_X, tx * 1.)
            call SaveReal(HY, retH, HY_KEY_DEST_Y, ty * 1.)
            call SaveEffectHandle(HY, retH, HY_KEY_FX, AddSpecialEffect("war3mapImported\\EarthlyEminence.mdl", GetUnitX(caster), GetUnitY(caster)))
            call SaveFogModifierHandle(HY, retH, HY_KEY_FOG, fm)
            set retTrig = null

            set cdTrig = CreateTrigger()
            set cdH = GetHandleId(cdTrig)
            call SaveUnitHandle(HY, cdH, HY_KEY_CASTER, caster)
            call TriggerRegisterTimerEvent(cdTrig, 1, true)
            call TriggerAddCondition(cdTrig, Condition(function OnCountdownTick))
            set cdTrig = null
        endif

        set caster = null
        set trig = null
        set fm = null
        return false
    endfunction

    function RelocateOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()

        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\NightElf\\NECancelDeath\\NECancelDeath.mdl", caster, "chest"))
        call PingMinimapEx(tx, ty, 4., 255, 0, 0, false)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 2.5, tx, ty, 300)

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnDelayUpdate))
        call SaveReal(HY, h, HY_KEY_DEST_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, ty * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffect("war3mapImported\\EarthlyEminence.mdl", tx, ty))
        // 共享降临进行中标记 4294
        call SaveInteger(HY, GetHandleId(caster), 4294, 1)

        set caster = null
        set trig = null
    endfunction

    function RelocateOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()

        if IsPathableTarget(caster, tx, ty) == false then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0KX'))
        else
            if IsPlayerSentinel(GetOwningPlayer(caster)) then
                if IsPointInRegion(scourgeFountainRegion, tx, ty) then
                    call EXStopUnit(caster)
                    call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n03Y'))
                endif
            else
                if IsPointInRegion(sentinelFountainRegion, tx, ty) then
                    call EXStopUnit(caster)
                    call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n03Y'))
                endif
            endif
        endif
        set caster = null
    endfunction

    function RelocateOnHeroInit takes nothing returns nothing
        set sentinelFountainRegion = CreateRegion()
        call RegionAddRect(sentinelFountainRegion, gg_rct_SentinelBuyArea)
        call RegionAddRect(sentinelFountainRegion, gg_rct_SentinelFountainOfLifeRange)
        set scourgeFountainRegion = CreateRegion()
        call RegionAddRect(scourgeFountainRegion, gg_rct_ScourgeBuyArea)
        call RegionAddRect(scourgeFountainRegion, gg_rct_ScourgeFountainOfLifeRange)
    endfunction

endscope
