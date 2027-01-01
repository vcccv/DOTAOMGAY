scope LivingArmor

    //***************************************************************************
    //*
    //*  活体护甲
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_LIVING_ARMOR = GetHeroSKillIndexBySlot(HERO_INDEX_TREANT_PROTECTOR, 3)

        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_CHARGES = 0
        private constant integer HY_KEY_TICK_COUNT = 1
        private constant integer HY_KEY_BLOCK_VALUE = 0
        private constant integer HY_KEY_HEAL_PER_TICK = 1
    endglobals

    private function UpdateNearestTarget takes unit candidate returns nothing
        local real dx = GetWidgetX(candidate) - Temp__ArrayReal[0]
        local real dy = GetWidgetY(candidate) - Temp__ArrayReal[1]
        local real dist = SquareRoot(dx * dx + dy * dy)

        if Temp__ArrayReal[2] > dist then
            set Temp__ArrayReal[2] = dist
            set Temp__ArrayUnit[1] = candidate
        endif
    endfunction

    private function IsValidBuildingType takes integer typeId returns boolean
        return typeId == 'u00M' or typeId == 'u00N' or typeId == 'u00D' or typeId == 'u00T' or typeId == 'usep' or typeId == 'utod' or typeId == 'unpl' or typeId == 'e00R' or typeId == 'e011' or typeId == 'e00S' or typeId == 'e019' or typeId == 'eaom' or typeId == 'eaoe' or typeId == 'etol'
    endfunction

    private function FindNearestTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()

        if IsUnitAlly(Temp__ArrayUnit[0], GetOwningPlayer(candidate)) and (IsUnitType(candidate, UNIT_TYPE_HERO) or (IsUnitType(candidate, UNIT_TYPE_STRUCTURE) and IsValidBuildingType(GetUnitTypeId(candidate)))) and UnitAlive(candidate) then
            call UpdateNearestTarget(candidate)
        endif

        set candidate = null
        return false
    endfunction

    private function FindNearestAlly takes unit caster returns unit
        set Temp__ArrayUnit[0] = caster
        set Temp__ArrayUnit[1] = null
        set Temp__ArrayReal[0] = GetSpellTargetX()
        set Temp__ArrayReal[1] = GetSpellTargetY()
        set Temp__ArrayReal[2] = 99999
        call GroupEnumUnitsInRange(AK, 0, 0, 99999, Condition(function FindNearestTargetFilter))
        return Temp__ArrayUnit[1]
    endfunction

    function GetLivingArmorBlock takes nothing returns real
        local trigger trig = LoadTriggerHandle(HY, GetHandleId(DETarget), 'A2ML')
        local integer h = GetHandleId(trig)
        local real blockValue = LoadReal(HY, h, HY_KEY_BLOCK_VALUE)
        local integer charges = LoadInteger(HY, h, HY_KEY_CHARGES)
        local real damage = DEDamage
        local real blocked = .0

        if damage > 5 and charges > 0 then
            call SaveInteger(HY, h, HY_KEY_CHARGES, charges - 1)
            set blocked = RMinBJ(damage, blockValue)
        endif

        set trig = null
        return blocked
    endfunction

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT) + 1

        if GetUnitAbilityLevel(target, 'A3KF') == 0 or LoadInteger(HY, h, HY_KEY_CHARGES) == 0 or tickCount >= 15 * 5 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call RemoveSavedHandle(HY, GetHandleId(target), 'A2ML')
            call UnitRemoveAbility(target, 'A3KF')
            call UnitRemoveAbility(target, 'B3KF')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
            call SetWidgetLife(target, GetWidgetLife(target) + LoadReal(HY, h, HY_KEY_HEAL_PER_TICK))
        endif

        set trig = null
        set target = null
        return false
    endfunction

    function LivingArmorOnSpellEffect takes nothing returns nothing
        local trigger trig
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A2ML')
        local integer h

        if target == null then
            set target = FindNearestAlly(caster)
        endif
        if HaveSavedHandle(HY, GetHandleId(target), 'A2ML') then
            set trig = LoadTriggerHandle(HY, GetHandleId(target), 'A2ML')
            set h = GetHandleId(trig)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveTriggerHandle(HY, GetHandleId(target), 'A2ML', trig)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerRegisterTimerEvent(trig, .2, true)
            call TriggerAddCondition(trig, Condition(function OnTick))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        endif

        call UnitAddPermanentAbility(target, 'A3KF')
        call SaveInteger(HY, h, HY_KEY_CHARGES, LoadInteger(HY, h, HY_KEY_CHARGES) + 3 + level)
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)
        call SaveReal(HY, h, HY_KEY_BLOCK_VALUE, 20. * level)
        call SaveReal(HY, h, HY_KEY_HEAL_PER_TICK, (1. + 3. * level) / 5.)

        set trig = null
        set caster = null
        set target = null
    endfunction

endscope
