scope ChakraMagic

    //***************************************************************************
    //*
    //*  查克拉魔法
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_MANA_RESTORE = 242
    endglobals

    private function ChakraMagicOnDelay takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real manaRestore = LoadReal(HY, h, HY_KEY_MANA_RESTORE)

        call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) + manaRestore)
        call UnitAddAbilityToTimed(target, 'A3DU' - 1 + LoadInteger(HY, h, HY_KEY_LEVEL), 1, 12, 'B3DU')
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIim\\AIimTarget.mdl", target, "origin"))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set target = null
        set t = null
        return false
    endfunction

    function ChakraMagicOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A112')

        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_MANA_RESTORE, (75 * level) * 1.)
        call TriggerRegisterTimerEvent(t, 0, false)
        call TriggerAddCondition(t, Condition(function ChakraMagicOnDelay))

        set t = null
        set caster = null
        set target = null
    endfunction

endscope
