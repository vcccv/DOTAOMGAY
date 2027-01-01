scope PulseNova

    //***************************************************************************
    //*
    //*  脉冲新星
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_PULSE_NOVA = GetHeroSKillIndexBySlot(HERO_INDEX_LESHRAC, 4)

        private unit NovaCaster
        private real NovaDamage

        private constant integer HY_KEY_CASTER = 2
    endglobals

    private function PulseNovaDamageEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        call UnitDamageTargetEx(NovaCaster, target, 1, NovaDamage)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl", target, "origin"))

        set target = null
    endfunction

    // 脉冲新星动作
    private function PulseNovaOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = GetUnitAbilityLevel(caster, 'A21F')
        local group g
        local boolean hasScepter = GetUnitAbilityLevel(caster, 'A21G') > 0

        if not hasScepter then
            set NovaDamage = 70 + 30 * level
        else
            set level = GetUnitAbilityLevel(caster, 'A21G')
            set NovaDamage = 140 + 20 * level
        endif

        if GetTriggerEvalCount(t) == 1 and hasScepter then
            call UnitAddPermanentAbility(caster, 'A345')
        endif

        // 脉冲新星结束 事件==死亡 or 魔法不足 or 释放关闭技能
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitState(caster, UNIT_STATE_MANA) < 20 * level or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and (GetSpellAbilityId() == 'A21H' or GetSpellAbilityId() == 'A27H' or GetSpellAbilityId() == 'A30J')) then
            call ToggleSkill.SetState(caster, 'A21F', false)
            if GetUnitAbilityLevel(caster, 'A21G') > 0 then
                call SetUnitAbilityCooldownAbsolute(caster, 'A21G', 1.)
            else
                call SetUnitAbilityCooldownAbsolute(caster, 'A21F', 1.)
            endif
            call UnitRemoveAbility(caster, 'A345')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT then
            call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) - 20 * level)
            set TempUnit = caster
            set NovaCaster = caster
            set g = AllocationGroup(354)
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 450, Condition(function FilterNonMagicImmuneLivingEnemy))
            call ForGroup(g, function PulseNovaDamageEnumUnit)
            call DeallocateGroup(g)
            set g = null
        endif

        set t = null
        set caster = null
        return false
    endfunction

    function PulseNovaOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl", caster, "origin"))
        call ToggleSkill.SetState(caster, 'A21F', true)
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerRegisterTimerEvent(t, 0, false)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function PulseNovaOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerEvaluate(t)

        set caster = null
        set t = null
    endfunction

endscope
