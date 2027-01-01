scope LeechSeed

    //***************************************************************************
    //*
    //*  寄生种子
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_LEECH_SEED = GetHeroSKillIndexBySlot(HERO_INDEX_TREANT_PROTECTOR, 2)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_HEAL_AMOUNT = 21

        private unit pulseTarget
        private real pulseHeal
    endglobals

    function LeechSeedHealMissileOnHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit target = MissileHitTargetUnit
        local real healAmount = LoadReal(HY, h, HY_KEY_HEAL_AMOUNT)

        call SetWidgetLife(target, GetWidgetLife(target) + healAmount)
        set target = null
    endfunction

    private function LaunchHealMissileEnum takes nothing returns nothing
        local trigger trig = LaunchMissileDummyById(pulseTarget, GetEnumUnit(), 'h0D8', "LeechSeedHealMissileOnHit", 400, false, true)

        call SaveReal(HY, GetHandleId(trig), HY_KEY_HEAL_AMOUNT, pulseHeal * 1.)
        set trig = null
    endfunction

    private function OnPulseTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call UnitRemoveAbility(target, 'A272')
            call UnitRemoveAbility(target, 'B0EL')
        else
            if GetTriggerEvalCount(trig) >= 6 then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call UnitRemoveAbility(target, 'A272')
                call UnitRemoveAbility(target, 'B0EL')
            endif
            call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\NightElf\\EntBirthTarget\\EntBirthTarget.mdl", target, "origin"))
            set TempUnit = caster
            set g = AllocationGroup(253)
            call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 500, Condition(function D2X))
            set pulseTarget = target
            set pulseHeal = 12 + 12 * level
            call ForGroup(g, function LaunchHealMissileEnum)
            call DeallocateGroup(g)
            call UnitDamageTargetEx(caster, target, 1, pulseHeal)
        endif

        set trig = null
        set caster = null
        set target = null
        set g = null
        return false
    endfunction

    private function ApplySeed takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call UnitAddPermanentAbility(target, 'A272')
        call TriggerRegisterTimerEvent(trig, .75, true)
        call TriggerAddCondition(trig, Condition(function OnPulseTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set trig = null
        set caster = null
        set target = null
    endfunction

    function LeechSeedOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplySeed()
        endif
    endfunction

endscope
