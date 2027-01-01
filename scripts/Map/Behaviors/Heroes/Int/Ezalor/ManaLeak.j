scope ManaLeak

    //***************************************************************************
    //*
    //*  法力流失
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24
        private constant integer HY_KEY_EFFECT = 32
    endglobals

    private function GetManaLeakAbilityFromLevel takes integer level returns integer
        if level == 1 then
            return 'A10Z'
        elseif level == 2 then
            return 'A111'
        elseif level == 3 then
            return 'A10Y'
        elseif level == 4 then
            return 'A110'
        endif
        return 0
    endfunction

    private function GetManaLeakBuffFromLevel takes integer level returns integer
        if level == 1 then
            return 'B09M'
        elseif level == 2 then
            return 'B09N'
        elseif level == 3 then
            return 'B09O'
        elseif level == 4 then
            return 'B09L'
        endif
        return 0
    endfunction

    private function ManaLeakOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real lastX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real lastY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real dist = GetDistanceBetween(lastX, lastY, x, y)
        local real leakValue = 0.0005 * dist * GetUnitState(target, UNIT_STATE_MAX_MANA)
        local integer evalCount = GetTriggerEvalCount(t)

        if IsUnitMagicImmune(target) then
            set leakValue = 0
        endif
        if dist > 300 then
            set leakValue = 0
        endif
        if leakValue > 1 and ModuloInteger(evalCount, 3) == 0 then
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\WingedSerpentMissile\\WingedSerpentMissile.mdl", target, "chest"))
        endif
        if leakValue > 0 then
            call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) - leakValue)
        endif

        call SaveReal(HY, h, HY_KEY_LAST_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, y * 1.)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or evalCount == (level + 4) * 10 or GetUnitAbilityLevel(target, GetManaLeakAbilityFromLevel(level)) == 0 then
            call UnitRemoveAbility(target, GetManaLeakAbilityFromLevel(level))
            call UnitRemoveAbility(target, GetManaLeakBuffFromLevel(level))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetUnitState(target, UNIT_STATE_MANA) < 1 then
            call CommonUnitAddStun(target, 1 + 0.5 * level, false)
            call UnitRemoveAbility(target, GetManaLeakAbilityFromLevel(level))
            call UnitRemoveAbility(target, GetManaLeakBuffFromLevel(level))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set target = null
        return false
    endfunction

    private function ApplyManaLeak takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A10X')

        call UnitAddPermanentAbility(target, GetManaLeakAbilityFromLevel(level))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("effects\\BasicWaterFlash.mdx", target, "chest"))
        call TriggerRegisterTimerEvent(t, 0.1, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function ManaLeakOnTick))

        set caster = null
        set target = null
        set t = null
    endfunction

    function ManaLeakOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyManaLeak()
        endif
    endfunction

endscope
