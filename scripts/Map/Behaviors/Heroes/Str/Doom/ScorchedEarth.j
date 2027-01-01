scope ScorchedEarth

    //***************************************************************************
    //*
    //*  焦土
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SCORCHED_EARTH = GetHeroSKillIndexBySlot(HERO_INDEX_DOOM, 2)

        private constant integer HY_KEY_STACKS = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 3
    endglobals

    private function OnBuffEvent takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer speedAbilId
        local integer regenAbilId

        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if level == 1 then
                set speedAbilId = 'A1OE'
                set regenAbilId = 'A1OJ'
            elseif level == 2 then
                set speedAbilId = 'A1OF'
                set regenAbilId = 'A1OH'
            elseif level == 3 then
                set speedAbilId = 'A1OG'
                set regenAbilId = 'A1OK'
            elseif level == 4 then
                set speedAbilId = 'A1OD'
                set regenAbilId = 'A1OF'
            endif
            call SetUnitAbilityLevel(caster, speedAbilId, 1)
            call UnitMakeAbilityPermanent(caster, true, speedAbilId)
            call SetUnitAbilityLevel(caster, regenAbilId, 1)
            call UnitMakeAbilityPermanent(caster, true, regenAbilId)
        else
            if LoadInteger(HY, h, HY_KEY_STACKS) < 1 then
                call UnitRemoveAbility(caster, 'A1OL')
                call UnitRemoveAbility(caster, 'A1ON')
                call UnitRemoveAbility(caster, 'A1OO')
                call UnitRemoveAbility(caster, 'A1OM')
                call UnitRemoveAbility(caster, 'B04J')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call RemoveSavedHandle(HY, GetHandleId(caster), 'SCRD')
            else
                call SaveInteger(HY, h, HY_KEY_STACKS, LoadInteger(HY, h, HY_KEY_STACKS) - 1)
            endif
        endif

        set trig = null
        set caster = null
        return false
    endfunction

    function ScorchedEarthOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig
        local integer h
        local integer level = GetUnitAbilityLevel(caster, 'A1OP')
        local integer bookAbilId = 0
        local integer speedAbilId = 0
        local integer regenAbilId = 0

        if level == 1 then
            set bookAbilId = 'A1OL'
            set speedAbilId = 'A1OE'
            set regenAbilId = 'A1OJ'
        elseif level == 2 then
            set bookAbilId = 'A1ON'
            set speedAbilId = 'A1OF'
            set regenAbilId = 'A1OH'
        elseif level == 3 then
            set bookAbilId = 'A1OO'
            set speedAbilId = 'A1OG'
            set regenAbilId = 'A1OK'
        elseif level == 4 then
            set bookAbilId = 'A1OM'
            set speedAbilId = 'A1OD'
            set regenAbilId = 'A0FF'
        endif

        if HaveSavedHandle(HY, GetHandleId(caster), 'SCRD') then
            set trig = LoadTriggerHandle(HY, GetHandleId(caster), 'SCRD')
            set h = GetHandleId(trig)
            call SaveInteger(HY, h, HY_KEY_STACKS, LoadInteger(HY, h, HY_KEY_STACKS) + 1)
            if LoadInteger(HY, h, HY_KEY_LEVEL) != level then
                call UnitRemoveAbility(caster, 'A1OL')
                call UnitRemoveAbility(caster, 'A1ON')
                call UnitRemoveAbility(caster, 'A1OO')
                call UnitRemoveAbility(caster, 'A1OM')
                call UnitRemoveAbility(caster, 'B04J')
                call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            endif
            call TriggerRegisterTimerEvent(trig, 6 + 2 * level, false)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 6 + 2 * level, false)
            call TriggerRegisterDeathEvent(trig, caster)
            call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
            call TriggerAddCondition(trig, Condition(function OnBuffEvent))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            call SaveTriggerHandle(HY, GetHandleId(caster), 'SCRD', trig)
        endif

        call UnitAddPermanentAbility(caster, bookAbilId)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), bookAbilId, false)
        call UnitMakeAbilityPermanent(caster, true, speedAbilId)
        call UnitMakeAbilityPermanent(caster, true, regenAbilId)
        call UnitMakeAbilityPermanent(caster, true, 'A33I')

        set caster = null
        set trig = null
    endfunction

endscope
