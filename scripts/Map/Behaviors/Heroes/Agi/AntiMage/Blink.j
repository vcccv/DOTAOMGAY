scope AntiMageBlink

    globals
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_BLINK_DUMMY = 293
    endglobals

    private function OnFadeUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer count = GetTriggerEvalCount(trig)
        local integer maxTicks = R2I(((.9 - 0.3) / .5) / .03)
        local integer dummyFadeStep = R2I(175 / maxTicks)
        local integer casterFadeStep = R2I((255 / maxTicks) * 1.75)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        if count > maxTicks then
            call SetUnitVertexColor(dummy, 255, 255, 255, 0)
            call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
            call ShowUnit(dummy, false)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SetUnitVertexColor(dummy, 255, 255, 255, 175 - dummyFadeStep * count)
            call SetUnitX(dummy, x)
            call SetUnitY(dummy, y)
            call SetUnitVertexColorEx(caster, -1, -1, -1, casterFadeStep * count)
        endif
        set trig = null
        set dummy = null
        set caster = null
        return false
    endfunction

    function BlinkOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = LoadUnitHandle(HY, GetHandleId(caster), HY_KEY_BLINK_DUMMY)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        call SetUnitX(dummy, x)
        call SetUnitY(dummy, y)
        call SetUnitX(caster, x)
        call SetUnitY(caster, y)
        call SetUnitVertexColorEx(caster, -1, -1, -1, 0)
        call SetUnitVertexColor(dummy, 255, 255, 255, 175)
        call SetUnitTimeScale(dummy, .5)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnFadeUpdate))

        set caster = null
        set dummy = null
        set trig = null
    endfunction

    function BlinkOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy
        local integer h = GetHandleId(caster)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real angle = AngleBetweenXY(x, y, GetSpellTargetX(), GetSpellTargetY())

        call UnitIncNoPathingCount(caster)
        call UnitAddPermanentAbility(caster, 'Aeth')
        set dummy = CreateUnit(GetOwningPlayer(caster), 'h06K', x, y, angle)
        call RemoveUnitToTimed(dummy, 5.)
        call SetUnitPathing(dummy, false)
        call UnitAddPermanentAbility(dummy, 'Aeth')
        call UnitAddPermanentAbility(dummy, 'Aloc')
        call UnitAddPermanentAbility(dummy, 'A04R')
        call SetUnitVertexColor(dummy, 255, 255, 255, 0)
        call SetUnitX(dummy, x)
        call SetUnitY(dummy, y)
        call SetUnitX(caster, x)
        call SetUnitY(caster, y)
        call SetUnitAnimation(dummy, "Spell Throw")
        call UnitDecNoPathingCount(caster)
        call UnitRemoveAbility(caster, 'Aeth')
        call SaveUnitHandle(HY, h, HY_KEY_BLINK_DUMMY, dummy)
        set caster = null
        set dummy = null
    endfunction

    function BlinkOnSpellChannel takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real range = GetAbilityRealLevelFieldById(GetSpellAbilityId(), level, ABILITY_LEVEL_DEF_DATA_DATA_A)
        call SetAbilityRealLevelField(GetSpellAbility(), level, ABILITY_LEVEL_DEF_DATA_DATA_A, range + GetUnitCastRangeBonus(caster))
        set caster = null
    endfunction

endscope
