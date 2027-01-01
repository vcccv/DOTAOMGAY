scope Enchant

    //***************************************************************************
    //*
    //*  魅惑
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function IsEnchantableCreep takes unit target returns boolean
        return IsUnitType(target, UNIT_TYPE_HERO) == false and IsUnitType(target, UNIT_TYPE_ANCIENT) == false and GetUnitTypeId(target) != 'n01E' and GetUnitTypeId(target) != 'n019'
    endfunction

    private function EnchantRemoveSlowOnDelay takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        call UnitRemoveAbility(target, 'Bslo')
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set target = null
        return false
    endfunction

    private function ApplyEnchantCreep takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call K7R(target)
        call TriggerRegisterTimerEvent(t, 0.01, false)
        call TriggerAddCondition(t, Condition(function EnchantRemoveSlowOnDelay))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SetUnitOwner(target, GetOwningPlayer(caster), true)
        if GetUnitAbilityLevel(caster, 'A0A8') == 0 then
            call UnitApplyTimedLife(target, 'BTLF', 80)
        else
            call UnitApplyTimedLife(target, 'BTLF', 180)
            call UnitAddMaxLife(target, 100 * GetUnitAbilityLevel(caster, 'A0A8'))
        endif
        call UnitAddPermanentAbility(target, 'Aeth')
        call UnitAddPermanentAbility(target, 'A12G')
        call I8X(target)

        set target = null
        set caster = null
        set t = null
    endfunction

    function EnchantOnSpellEffect takes nothing returns nothing
        if IsEnchantableCreep(GetSpellTargetUnit()) then
            call ApplyEnchantCreep()
        endif
    endfunction

endscope
