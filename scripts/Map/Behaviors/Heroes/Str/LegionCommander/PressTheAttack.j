scope PressTheAttack

    //***************************************************************************
    //*
    //*  强攻
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_PRESS_THE_ATTACK = GetHeroSKillIndexBySlot(HERO_INDEX_LEGION_COMMANDER, 2)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TICK_COUNT = 34
    endglobals

    private function OnHealTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT) + 1

        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or tickCount > 50 or GetUnitAbilityLevel(target, 'A2J4') == 0 then
            call UnitRemoveAbility(target, 'A2J4')
            call FlushChildHashtable(HY, h)
            call RemoveSavedHandle(HY, GetHandleId(target), 'A2J2')
            call DestroyTrigger(trig)
        else
            call SetWidgetLife(target, GetWidgetLife(target) + 2 + 1 * level)
            if ModuloInteger(tickCount, 10) == 1 then
                call AttachEffectUntilDeathOrTimeout("Abilities\\Spells\\Orc\\SpiritLink\\SpiritLinkZapTarget.mdl", target, "chest", 1.9)
            endif
        endif

        set trig = null
        set target = null
        return false
    endfunction

    function PressTheAttackOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A2J2')
        local trigger trig
        local integer h

        if HaveSavedHandle(HY, GetHandleId(target), 'A2J2') then
            set trig = LoadTriggerHandle(HY, GetHandleId(target), 'A2J2')
            set h = GetHandleId(trig)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveTriggerHandle(HY, GetHandleId(target), 'A2J2', trig)
            call TriggerRegisterTimerEvent(trig, .1, true)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnHealTick))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        endif

        call GBX(target)
        call UnitAddPermanentAbilitySetLevel(target, 'A2J4', level)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)
        call TriggerEvaluate(trig)

        set caster = null
        set target = null
        set trig = null
    endfunction

endscope
