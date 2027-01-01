scope Macropyre

    //***************************************************************************
    //*
    //*  烈焰焚身
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MACROPYRE = GetHeroSKillIndexBySlot(HERO_INDEX_TWIN_HEAD_DRAGON, 4)

        private constant integer MACROPYRE_ABILITY_ID = 'A0O5'
        private constant integer MACROPYRE_SCEPTER_ABILITY_ID = 'A1B1'
        private constant integer MACROPYRE_NORMAL_DUMMY_ID = 'A0OE'
        private constant integer MACROPYRE_SCEPTER_DUMMY_ID = 'A1B2'

        private constant integer HY_KEY_IS_UPGRADED = 0
        private constant integer HY_KEY_MAX_DIST = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_START_X = 6
        private constant integer HY_KEY_START_Y = 7
        private constant integer HY_KEY_ANGLE = 137

        private unit array macropyreDummy
    endglobals

    private function OnLoopUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real sx = LoadReal(HY, h, HY_KEY_START_X)
        local real sy = LoadReal(HY, h, HY_KEY_START_Y)
        local integer pid = GetPlayerId(GetOwningPlayer(caster))
        local integer step = GetTriggerEvalCount(trig)
        local real tx = sx + 150 * step * Cos(angle)
        local real ty = sy + 150 * step * Sin(angle)
        local real maxDistance = LoadReal(HY, h, HY_KEY_MAX_DIST)

        call IssuePointOrderById(macropyreDummy[pid], 852488, tx, ty)
        if step * 150. >= maxDistance then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call SetUnitAnimation(caster, "stand")
        endif

        set trig = null
        set caster = null
        return false
    endfunction

    function MacropyreOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle = Atan2(ty - GetUnitY(caster), tx - GetUnitX(caster))
        local integer level = GetUnitAbilityLevel(caster, MACROPYRE_ABILITY_ID)
        local integer dummyAbilId = MACROPYRE_NORMAL_DUMMY_ID
        local real maxDistance = 900. + GetUnitCastRangeBonus(caster)
        local integer pid = GetPlayerId(GetOwningPlayer(caster))

        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, false)
        if level == 0 then
            set level = GetUnitAbilityLevel(caster, MACROPYRE_SCEPTER_ABILITY_ID)
            set dummyAbilId = MACROPYRE_SCEPTER_DUMMY_ID
            call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, true)
            set maxDistance = 1800. + GetUnitCastRangeBonus(caster)
        endif

        call SetUnitAnimation(caster, "spell")
        set macropyreDummy[pid] = CreateUnit(GetOwningPlayer(caster), 'e00E', tx, ty, 0)
        call UnitAddPermanentAbility(macropyreDummy[pid], dummyAbilId)
        call SetUnitAbilityLevel(macropyreDummy[pid], dummyAbilId, level)

        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_START_X, GetUnitX(caster))
        call SaveReal(HY, h, HY_KEY_START_Y, GetUnitY(caster))
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_MAX_DIST, maxDistance)

        if dummyAbilId == MACROPYRE_NORMAL_DUMMY_ID then
            call TriggerRegisterTimerEvent(trig, .1, true)
        else
            call TriggerRegisterTimerEvent(trig, .05, true)
        endif
        call TriggerAddCondition(trig, Condition(function OnLoopUpdate))

        set trig = null
        set caster = null
    endfunction

endscope
