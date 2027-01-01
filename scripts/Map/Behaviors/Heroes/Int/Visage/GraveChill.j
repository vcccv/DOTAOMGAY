scope GraveChill

    //***************************************************************************
    //*
    //*  黄泉颤抖
    //*
    //***************************************************************************
    private function ApplyGraveChillBuff takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A08X')

        call UnitAddAbilityToTimed(caster, 'A3KH', 1, 2 + level, 'B3KH')

        set caster = null
    endfunction

    function GraveChillOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyGraveChillBuff()
        endif
    endfunction

endscope
