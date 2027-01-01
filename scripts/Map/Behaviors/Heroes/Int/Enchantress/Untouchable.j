scope Untouchable

    //***************************************************************************
    //*
    //*  不可侵犯
    //*
    //***************************************************************************
    private function UntouchableOnTriggered takes nothing returns nothing
        local unit owner
        local unit attacker

        if GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT then
            set owner = GetSpellTargetUnit()
            set attacker = GetTriggerUnit()
        else
            set owner = GetTriggerUnit()
            set attacker = GetAttacker()
        endif

        if IsUnitEnemy(attacker, GetOwningPlayer(owner)) and IsUnitType(attacker, UNIT_TYPE_STRUCTURE) == false and IsUnitMagicImmune(attacker) == false then
            call UnitAddAbilityToTimed(attacker, 'A3EK' - 1 + GetUnitAbilityLevel(owner, 'A0DW'), 1, 4., 'B38B')
        endif

        set owner = null
        set attacker = null
    endfunction

    private function UntouchableCondition takes nothing returns boolean
        if GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT then
            return GetUnitAbilityLevel(GetSpellTargetUnit(), 'A0DW') > 0 and not IsUnitBroken(GetSpellTargetUnit())
        endif
        return GetUnitAbilityLevel(GetTriggerUnit(), 'A0DW') > 0 and not IsUnitBroken(GetTriggerUnit())
    endfunction

    function UntouchableOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function UntouchableCondition))
        call TriggerAddAction(t, function UntouchableOnTriggered)

        set t = null
    endfunction

endscope
