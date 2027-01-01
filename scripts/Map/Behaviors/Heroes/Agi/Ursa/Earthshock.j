scope Earthshock

    //***************************************************************************
    //*
    //*  震撼大地
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_EARTHSHOCK = GetHeroSKillIndexBySlot(HERO_INDEX_URSA, 1)
    endglobals

    private function CastImpactDummy takes unit caster, integer level returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        call UnitAddAbility(dummy, 'A3IC')
        call SetUnitAbilityLevel(dummy, 'A3IC', level)
        call IssueImmediateOrderById(dummy, 852096)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitX(caster), GetUnitY(caster)))
        set dummy = null
    endfunction

    private function OnLeapUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, 'u')
        local integer level = LoadInteger(HY, h, 'l')
        local real remainingDist = LoadReal(HY, h, 'r')
        local real totalDist = LoadReal(HY, h, 'd')
        local real angle = LoadReal(HY, h, 'a')
        local real targetX = GetUnitX(caster) + 10. * Cos(angle * bj_DEGTORAD)
        local real targetY = GetUnitY(caster) + 10. * Sin(angle * bj_DEGTORAD)
        local real maxHeight = 83.0
        local real currentHeight = (1.0 - remainingDist / totalDist) * maxHeight * 2.0

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call CastImpactDummy(caster, level)
            call UnitDecNoPathingCount(caster)
            if not IsUnitModelFlying(caster) then
                call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster), 0)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if currentHeight > maxHeight then
                set currentHeight = maxHeight * 2.0 - currentHeight
            endif
            if not IsUnitModelFlying(caster) then
                call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster) + RMaxBJ(currentHeight, 0.0), 0)
            endif

            call SetUnitX(caster, CoordinateX50(targetX))
            call SetUnitY(caster, CoordinateY50(targetY))
            call SaveReal(HY, h, 'r', remainingDist - 10.0)
            call EXSetUnitFacing(caster, angle)

            if currentHeight < 1.0 and remainingDist - totalDist != 0.0 then
                call CastImpactDummy(caster, level)
                call SetUnitAnimation(caster, "stand")
                call UnitDecNoPathingCount(caster)
                if not IsUnitModelFlying(caster) then
                    call SetUnitFlyHeight(caster, GetUnitDefaultFlyHeight(caster), 0)
                endif
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        endif

        set caster = null
        set trig = null
        return false
    endfunction

    function EarthshockOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local trigger trig
        local integer h
        local real angle

        if IsUnitRooted(caster) then
            call CastImpactDummy(caster, level)
        else
            set angle = GetUnitFacing(caster)
            call UnitAddPermanentAbility(caster, 'Amrf')
            call UnitRemoveAbility(caster, 'Amrf')
            call UnitIncNoPathingCount(caster)

            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerAddCondition(trig, Condition(function OnLeapUpdate))
            call TriggerRegisterTimerEvent(trig, 0.01, true)
            call SaveUnitHandle(HY, h, 'u', caster)
            call SaveReal(HY, h, 'd', 250.)
            call SaveReal(HY, h, 'r', 250.)
            call SaveReal(HY, h, 's', 1000)
            call SaveReal(HY, h, 'a', angle)
            call SaveInteger(HY, h, 'l', level)
            set trig = null
        endif

        set caster = null
    endfunction

endscope
