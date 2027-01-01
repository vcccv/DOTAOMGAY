scope StaticRemnant

    //***************************************************************************
    //*
    //*  残影
    //*
    //***************************************************************************
    globals
        private unit RemnantDummy
        private real RemnantDamage

        private constant integer HY_KEY_FACING = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_SPAWN_FX_1 = 3
        private constant integer HY_KEY_SPAWN_FX_2 = 4
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_POS_X = 6
        private constant integer HY_KEY_POS_Y = 7
        private constant integer HY_KEY_REMNANT_UNIT = 8
        private constant integer HY_KEY_TIMER_TRIGGER = 9
    endglobals

    private function StaticRemnantDamageEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\ChimaeraLightningMissile\\ChimaeraLightningMissile.mdl", GetUnitX(target), GetUnitY(target)))
        call UnitDamageTargetEx(RemnantDummy, target, 1, RemnantDamage)

        set target = null
    endfunction

    private function StaticRemnantOnTriggerEvent takes nothing returns boolean
        local trigger rangeTrig = GetTriggeringTrigger()
        local integer rangeHandle = GetHandleId(rangeTrig)
        local trigger timerTrig = LoadTriggerHandle(HY, rangeHandle, HY_KEY_TIMER_TRIGGER)
        local integer timerHandle = GetHandleId(timerTrig)
        local unit remnant = LoadUnitHandle(HY, rangeHandle, HY_KEY_REMNANT_UNIT)
        local group g = null
        local integer level = LoadInteger(HY, rangeHandle, HY_KEY_LEVEL)

        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call ShowUnit(remnant, false)
            call KillUnit(remnant)
            call FlushChildHashtable(HY, timerHandle)
            call DestroyTrigger(timerTrig)
            call FlushChildHashtable(HY, rangeHandle)
            call DestroyTrigger(rangeTrig)
        elseif IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(remnant)) and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(GetTriggerUnit()) then
            set g = AllocationGroup(164)
            set TempUnit = remnant
            set RemnantDummy = remnant
            set RemnantDamage = 100 + 40 * level
            call GroupEnumUnitsInArea(g, GetUnitX(remnant), GetUnitY(remnant), 260, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function StaticRemnantDamageEnumUnit)
            call DeallocateGroup(g)
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\Bolt\\BoltImpact.mdl", GetUnitX(remnant), GetUnitY(remnant)))
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\Bolt\\BoltImpact.mdl", GetUnitX(remnant), GetUnitY(remnant)))
            call ShowUnit(remnant, false)
            call KillUnit(remnant)
            call FlushChildHashtable(HY, timerHandle)
            call DestroyTrigger(timerTrig)
            call FlushChildHashtable(HY, rangeHandle)
            call DestroyTrigger(rangeTrig)
        endif

        set timerTrig = null
        set rangeTrig = null
        set remnant = null
        set g = null
        return false
    endfunction

    private function StaticRemnantOnTick takes nothing returns boolean
        local trigger timerTrig = GetTriggeringTrigger()
        local integer timerHandle = GetHandleId(timerTrig)
        local trigger rangeTrig = null
        local integer rangeHandle
        local unit remnant = null
        local integer level
        local real x = LoadReal(HY, timerHandle, HY_KEY_POS_X)
        local real y = LoadReal(HY, timerHandle, HY_KEY_POS_Y)
        local real facing
        local integer tickCount = GetTriggerEvalCount(timerTrig)

        if tickCount == 1 then
            call DestroyEffect(LoadEffectHandle(HY, timerHandle, HY_KEY_SPAWN_FX_1))
        elseif tickCount == 2 then
            call DestroyEffect(LoadEffectHandle(HY, timerHandle, HY_KEY_SPAWN_FX_2))
            set rangeTrig = CreateTrigger()
            set rangeHandle = GetHandleId(rangeTrig)
            set level = LoadInteger(HY, timerHandle, HY_KEY_LEVEL)
            set facing = LoadReal(HY, timerHandle, HY_KEY_FACING)
            set remnant = CreateUnit(GetOwningPlayer(LoadUnitHandle(HY, timerHandle, HY_KEY_CASTER)), 'h07F', x, y, facing)
            call SetUnitVertexColor(remnant, 255, 255, 255, 100)
            call UnitApplyTimedLife(remnant, 'BTLF', 12)
            call SaveUnitHandle(HY, timerHandle, HY_KEY_REMNANT_UNIT, remnant)
            call SaveUnitHandle(HY, rangeHandle, HY_KEY_REMNANT_UNIT, remnant)
            call SaveTriggerHandle(HY, rangeHandle, HY_KEY_TIMER_TRIGGER, timerTrig)
            call SaveInteger(HY, rangeHandle, HY_KEY_LEVEL, level)
            call TriggerRegisterUnitInRange(rangeTrig, remnant, 235, null)
            call TriggerRegisterUnitEvent(rangeTrig, remnant, EVENT_UNIT_DEATH)
            call TriggerAddCondition(rangeTrig, Condition(function StaticRemnantOnTriggerEvent))
            call DestroyEffect(AddSpecialEffectTarget("effects\\ManaFlareBoltImpact_NoSound.mdx", remnant, "origin"))
        elseif tickCount > 2 then
            set remnant = LoadUnitHandle(HY, timerHandle, HY_KEY_REMNANT_UNIT)
            call DestroyEffect(AddSpecialEffectTarget("effects\\ManaFlareBoltImpact_NoSound.mdx", remnant, "origin"))
        endif

        set timerTrig = null
        set rangeTrig = null
        set remnant = null
        return false
    endfunction

    function StaticRemnantOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)

        call TriggerRegisterTimerEvent(t, 0.5, true)
        call TriggerAddCondition(t, Condition(function StaticRemnantOnTick))
        call SaveReal(HY, h, HY_KEY_POS_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_POS_Y, y * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A14P'))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_FACING, GetUnitFacing(caster) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_SPAWN_FX_1, AddSpecialEffect("Abilities\\Spells\\Orc\\LightningShield\\LightningShieldTarget.mdl", x, y))
        call SaveEffectHandle(HY, h, HY_KEY_SPAWN_FX_2, AddSpecialEffect("effects\\Static_Remnant_FX.mdx", x, y))

        set caster = null
        set t = null
    endfunction

endscope
