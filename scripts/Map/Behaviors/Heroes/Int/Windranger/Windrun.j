scope Windrun

    //***************************************************************************
    //*
    //*  风行
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_LEFT_HAND_FX = 175
        private constant integer HY_KEY_RIGHT_HAND_FX = 176
        private constant integer HY_KEY_BUFF_ABILITY = 247
    endglobals

    private function WindrunOnEffectTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        call DestroyEffect(AddSpecialEffect("effects\\Tornado.mdx", GetUnitX(caster), GetUnitY(caster)))
        if GetTriggerEvalCount(t) > 10 * (2 + 0.75 * level) or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_LEFT_HAND_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_RIGHT_HAND_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        return false
    endfunction

    function WindrunOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A14I')
        local integer buffAbilityId

        if level == 1 then
            set buffAbilityId = 'A135'
        elseif level == 2 then
            set buffAbilityId = 'A12O'
        elseif level == 3 then
            set buffAbilityId = 'A134'
        elseif level == 4 then
            set buffAbilityId = 'A139'
        endif

        call EnableAttackEffectByTime(0, 7)
        call UnitAddAbilityToTimed(caster, buffAbilityId, 1, 2 + level, 'B09W')
        call UnitMakeAbilityPermanent(caster, true, 'ACes')
        call UnitMakeAbilityPermanent(caster, true, 'A12M')
        call UnitMakeAbilityPermanent(caster, true, 'A133')
        call UnitMakeAbilityPermanent(caster, true, 'A132')
        call UnitMakeAbilityPermanent(caster, true, 'A131')
        call UnitMakeAbilityPermanent(caster, true, 'A13A')
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), buffAbilityId, false)
        call TriggerRegisterTimerEvent(t, 0.1, true)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function WindrunOnEffectTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_BUFF_ABILITY, buffAbilityId)
        call SaveEffectHandle(HY, h, HY_KEY_LEFT_HAND_FX, AddSpecialEffectTarget("effects\\Tornado.mdx", caster, "hand,left"))
        call SaveEffectHandle(HY, h, HY_KEY_RIGHT_HAND_FX, AddSpecialEffectTarget("effects\\Tornado.mdx", caster, "hand,right"))
        call UnitDodgeMissile(caster)

        set caster = null
        set t = null
    endfunction

endscope
