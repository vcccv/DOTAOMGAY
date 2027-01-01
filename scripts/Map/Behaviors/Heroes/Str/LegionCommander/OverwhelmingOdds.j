scope OverwhelmingOdds

    //***************************************************************************
    //*
    //*  压倒性优势
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_OVERWHELMING_ODDS = GetHeroSKillIndexBySlot(HERO_INDEX_LEGION_COMMANDER, 1)

        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_SPEED_BONUS = 1

        private integer creepCount
        private integer heroCount
        private integer castLevel
    endglobals

    private function DamageTargetEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if (IsUnitType(target, UNIT_TYPE_SUMMONED) and IsUnitBrewmasterElement(target) == false and GetUnitAbilityLevel(target, 'ACrk') == 0 and GetUnitAbilityLevel(target, 'A12G') == 0) or IsUnitIllusion(target) then
            call UnitDamageTargetEx(GetTriggerUnit(), target, 1, GetUnitState(target, UNIT_STATE_MAX_LIFE) * .5)
        endif
        call UnitDamageTargetEx(GetTriggerUnit(), target, 1, 50 * castLevel + (12 + castLevel * 2) * creepCount + (5 + castLevel * 15) * heroCount)
        set target = null
    endfunction

    private function CountTargetEnum takes nothing returns nothing
        if IsUnitType(GetEnumUnit(), UNIT_TYPE_HERO) then
            set heroCount = heroCount + 1
        else
            set creepCount = creepCount + 1
        endif
    endfunction

    private function OnSpeedBuffTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        if ticks >= 5 * 7 or GetUnitAbilityLevel(caster, 'C020') == 0 then
            call UnitRemoveAbility(caster, 'C020')
            call UnitRemoveAbility(caster, 'D020')
            call J8X(caster, LoadInteger(HY, h, HY_KEY_SPEED_BONUS))
            call PauseTimer(tm)
            call DestroyTimer(tm)
            call FlushChildHashtable(HY, h)
            call RemoveSavedHandle(HY, GetHandleId(caster), 'A2JB')
        else
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks + 1)
        endif

        set caster = null
        set tm = null
    endfunction

    function OverwhelmingOddsOnSpellEffect takes nothing returns nothing
        local timer tm
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local integer level = GetUnitAbilityLevel(caster, 'A2JB')
        local group g = AllocationGroup(470)
        local integer h
        local integer speedBonus

        call DestroyEffect(AddSpecialEffect("war3mapImported\\OverwhelmingOdds.mdx", tx, ty))
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, tx, ty, 330, Condition(function FilterLivingEnemyNonStructureNonWard))
        set creepCount = 0
        set heroCount = 0
        set castLevel = level
        call ForGroup(g, function CountTargetEnum)
        call ForGroup(g, function DamageTargetEnum)
        call DeallocateGroup(g)

        set speedBonus = 9 * heroCount + 3 * creepCount
        if speedBonus > 0 then
            call J6X(caster, speedBonus)
            call UnitAddPermanentAbility(caster, 'C020')
            if HaveSavedHandle(HY, GetHandleId(caster), 'A2JB') then
                set tm = LoadTimerHandle(HY, GetHandleId(caster), 'A2JB')
                set h = GetHandleId(tm)
            else
                set tm = CreateTimer()
                set h = GetHandleId(tm)
                call SaveTimerHandle(HY, GetHandleId(caster), 'A2JB', tm)
                call TimerStart(tm, .2, true, function OnSpeedBuffTick)
            endif
            call SaveInteger(HY, h, HY_KEY_TICKS, 0)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveInteger(HY, h, HY_KEY_SPEED_BONUS, LoadInteger(HY, h, HY_KEY_SPEED_BONUS) + speedBonus)
        endif

        set caster = null
        set tm = null
        set g = null
    endfunction

endscope
