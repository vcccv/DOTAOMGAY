scope Enrage

    //***************************************************************************
    //*
    //*  激怒
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ENRAGE = GetHeroSKillIndexBySlot(HERO_INDEX_URSA, 4)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_UPGRADED = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LAST_BONUS = 238
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer bonusDamage
        local integer prevBonus

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetUnitAbilityLevel(caster, 'B02H') == 0 and GetTriggerEvalCount(trig) > 4) or (GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT and GetSpellTargetUnit() == caster and FDX(GetSpellAbilityId())) then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call UnitRemoveAbility(caster, 'B02H')
            call SaveInteger(HY, GetHandleId(caster), 'a068', 0)
            call UnitUpdateCommonAttackDamageBonus(caster)
        else
            if LoadBoolean(HY, h, HY_KEY_IS_UPGRADED) then
                set bonusDamage = R2I(GetUnitState(caster, UNIT_STATE_MAX_LIFE) * (.04 + .01 * LoadInteger(HY, h, HY_KEY_LEVEL)))
            else
                set bonusDamage = R2I(GetWidgetLife(caster) * (.04 + .01 * LoadInteger(HY, h, HY_KEY_LEVEL)))
            endif
            set prevBonus = LoadInteger(HY, h, HY_KEY_LAST_BONUS)
            if bonusDamage != prevBonus then
                call SaveInteger(HY, h, HY_KEY_LAST_BONUS, bonusDamage)
                call SaveInteger(HY, GetHandleId(caster), 'a068', bonusDamage)
                call UnitUpdateCommonAttackDamageBonus(caster)
            endif
        endif

        set trig = null
        set caster = null
        return false
    endfunction

    function EnrageOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerRegisterTimerEvent(trig, .25, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LAST_BONUS, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, GetSpellAbilityId() == 'A443')
        call GBX(caster)

        set caster = null
        set trig = null
    endfunction

endscope
