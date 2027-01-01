scope ColdFeet

    //***************************************************************************
    //*
    //*  寒霜之足
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_START_X = 6
        private constant integer HY_KEY_START_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_OVERHEAD_FX = 32
        private constant integer HY_KEY_GROUND_FX = 176
    endglobals

    private function ColdFeetOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real startX = LoadReal(HY, h, HY_KEY_START_X)
        local real startY = LoadReal(HY, h, HY_KEY_START_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real damage = (100 + 50 * level) / 4
        local integer tick = GetTriggerEvalCount(t)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetDistanceBetween(startX, startY, GetUnitX(target), GetUnitY(target)) > 765 or GetUnitAbilityLevel(target, 'B0CC') == 0 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_OVERHEAD_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_GROUND_FX))
            call UnitRemoveAbility(target, 'A1J9')
            call UnitRemoveAbility(target, 'B0CC')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif tick == 8 or tick == 16 or tick == 25 or tick == 34 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_OVERHEAD_FX))
            call SaveEffectHandle(HY, h, HY_KEY_OVERHEAD_FX, AddSpecialEffectTarget("war3mapImported\\ShivasEnchantment.mdx", target, "overhead"))
            call UnitDamageTargetEx(caster, target, 1, damage)
        elseif tick > 39 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_GROUND_FX))
            call UnitRemoveAbility(target, 'A1J9')
            call UnitRemoveAbility(target, 'B0CC')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call CommonUnitAddStun(target, 0.5 + 0.75 * level, false)
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyColdFeet takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A1MG')
        local string groundFx = "Doodads\\Cinematic\\GlowingRunes\\GlowingRunes4.mdl"

        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif

        call UnitAddPermanentAbility(target, 'A1J9')
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_START_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, GetUnitY(target) * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_OVERHEAD_FX, AddSpecialEffectTarget("war3mapImported\\ShivasEnchantment.mdx", target, "overhead"))
        call SaveEffectHandle(HY, h, HY_KEY_GROUND_FX, AddSpecialEffect(groundFx, GetUnitX(target), GetUnitY(target)))
        call TriggerRegisterTimerEvent(t, 0.1, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function ColdFeetOnTick))

        set caster = null
        set target = null
        set t = null
    endfunction

    function ColdFeetOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyColdFeet()
        endif
    endfunction

endscope
