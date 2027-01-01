
scope DarkRift

    globals
        constant integer SKILL_INDEX_DARK_RIFT = GetHeroSKillIndexBySlot(HERO_INDEX_PIT_LORD, 4)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_PORTAL_DUMMY = 393
    endglobals

    private function OnTeleportAlly takes nothing returns nothing
        local unit ally = GetEnumUnit()
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Items\\AIil\\AIilTarget.mdl", GetUnitX(ally), GetUnitY(ally)))
        call StartTimedUnitFlag(ally, 4406, 1)
        call SetUnitPosition(ally, TempReal1, TempReal2)
        call PanCameraToTimedForPlayer(GetOwningPlayer(ally), TempReal1, TempReal2, 0)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Items\\AIil\\AIilTarget.mdl", GetUnitX(ally), GetUnitY(ally)))
        set ally = null
    endfunction

    private function OnResetCancelAbility takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local unit caster = LoadUnitHandle(ObjectHashTable, GetHandleId(tm), 0)
        call UnitRemoveAbility(caster, 'A2MB')
        call UnitAddPermanentAbility(caster, 'A2MB')
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
        set caster = null
    endfunction

    private function ScheduleResetCancel takes unit caster returns nothing
        local timer tm = CreateTimer()
        call SaveUnitHandle(ObjectHashTable, GetHandleId(tm), 0, caster)
        call TimerStart(tm, 0, false, function OnResetCancelAbility)
        set tm = null
    endfunction

    private function IsValidTeleportAllyFilter takes nothing returns boolean
        return IsUnitAlly(GetFilterUnit(), GetOwningPlayer(TempUnit)) and not IsUnitDummy(GetFilterUnit()) and not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false and IsPlayerValid(GetOwningPlayer(GetFilterUnit()))
    endfunction

    private function TeleportGroup takes unit caster, unit target returns nothing
        local group g = AllocationGroup(376)
        local real x1 = GetWidgetX(caster)
        local real y1 = GetWidgetY(caster)
        local real x2 = GetWidgetX(target)
        local real y2 = GetWidgetY(target)
        call DestroyEffect(AddSpecialEffect("Doodads\\Cinematic\\ShimmeringPortal\\ShimmeringPortal.mdl", x1, y1))
        call DestroyEffect(AddSpecialEffect("Doodads\\Cinematic\\ShimmeringPortal\\ShimmeringPortal.mdl", x2, y2))
        set TempReal1 = x2
        set TempReal2 = y2
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x1, y1, 450, Condition(function IsValidTeleportAllyFilter))
        call ForGroup(g, function OnTeleportAlly)
        call DeallocateGroup(g)
        call ToggleSkill.SetState(caster, 'A0R0', false)
        set g = null
    endfunction

    private function OnChannelMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local player casterPlayer = GetOwningPlayer(caster)
        local boolean isCancelled = GetSpellAbilityId() == 'A2MB'
        if IsUnitDeath(target) or IsUnitDeath(caster) or target == null or caster == null or isCancelled then
            if isCancelled then
                call ScheduleResetCancel(caster)
            else
                call InterfaceErrorForPlayer(casterPlayer, GetObjectName('n03F'))
            endif
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call UnitRemoveType(target, UNIT_TYPE_PEON)
            call ToggleSkill.SetState(caster, 'A0R0', false)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            set trig = null
            set caster = null
            set target = null
            set casterPlayer = null
            return false
        endif
        if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call TeleportGroup(caster, target)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set target = null
        set casterPlayer = null
        return false
    endfunction

    private function OnNearestTargetFilter takes nothing returns boolean
        local real distance
        if IsUnitAlly(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit())) == false or IsUnitWard(GetFilterUnit()) or GetOwningPlayer(GetFilterUnit()) == Player(15) or IsUnitDeath(GetFilterUnit()) then
            return false
        endif
        if IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) or LWO(GetFilterUnit()) then
            set distance = GetDistanceBetween(TempReal2, TempReal3, GetUnitX(GetFilterUnit()), GetUnitY(GetFilterUnit()))
            if distance < TempReal1 then
                set TempReal1 = distance
                set TempUnit = GetFilterUnit()
            endif
        endif
        return false
    endfunction

    private function FindNearestRiftTarget takes unit caster returns unit
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local group g = AllocationGroup(377)
        set TempUnit = null
        set TempReal1 = 9999
        set TempReal2 = x
        set TempReal3 = y
        call GroupEnumUnitsInArea(g, x, y, 4000, Condition(function OnNearestTargetFilter))
        call DeallocateGroup(g)
        set g = null
        return TempUnit
    endfunction

    private function OnPortalEffectTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit portalDummy = LoadUnitHandle(HY, h, HY_KEY_PORTAL_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer maxCount = 90
        local integer count = GetTriggerEvalCount(trig)
        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A2MB' then
            call KillUnit(portalDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            set trig = null
            set portalDummy = null
            set caster = null
            return false
        endif
        if level == 1 then
            set maxCount = 160
        elseif level == 2 then
            set maxCount = 120
        endif
        call SetUnitX(portalDummy, GetUnitX(caster))
        call SetUnitY(portalDummy, GetUnitY(caster))
        if count > maxCount then
            call KillUnit(portalDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif count == 30 then
            call UnitRemoveAbility(portalDummy, 'Aloc')
            call ShowUnit(portalDummy, true)
            call UnitAddAbility(portalDummy, 'Aloc')
        endif
        set trig = null
        set portalDummy = null
        set caster = null
        return false
    endfunction

    private function StartDarkRift takes unit caster returns nothing
        local trigger trig
        local integer h
        local unit target = GetSpellTargetUnit()
        local unit portalDummy
        if target == null then
            set target = FindNearestRiftTarget(caster)
        endif
        if target == null then
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n03H'))
            return
        endif
        call ToggleSkill.SetState(caster, 'A0R0', true)

        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            call PingMinimapEx(GetUnitX(target), GetUnitY(target), 3, 255, 255, 255, false)
        endif
        call TriggerRegisterTimerEvent(trig, 7 - GetUnitAbilityLevel(caster, 'A0R0'), false)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnChannelMonitor))
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("war3mapImported\\DarkHands.mdl", target, "overhead"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call UnitAddType(target, UNIT_TYPE_PEON)

        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnPortalEffectTick))
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A0R0'))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        set portalDummy = CreateUnit(GetOwningPlayer(caster), 'h098', GetUnitX(caster), GetUnitY(caster), 0)
        call SaveUnitHandle(HY, h, HY_KEY_PORTAL_DUMMY, portalDummy)
        call UnitRemoveAbility(portalDummy, 'Aloc')
        call ShowUnit(portalDummy, false)

        set trig = null
        set target = null
        set portalDummy = null
    endfunction

    function DarkRiftOnSpellCast takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        if target != null then
            if IsUnitEnemy(target, GetOwningPlayer(caster)) or LWO(target) == false then
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n041'))
            endif
        else
            set target = FindNearestRiftTarget(caster)
        endif
        if target == null then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n040'))
        endif
        set target = null
        set caster = null
    endfunction

    // 黑暗之门
    function DarkRiftOnSpellEffect takes nothing returns nothing
        call StartDarkRift(GetTriggerUnit())
    endfunction

endscope
