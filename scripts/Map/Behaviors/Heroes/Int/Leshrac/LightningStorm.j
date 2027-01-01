scope LightningStorm

    //***************************************************************************
    //*
    //*  闪电风暴
    //*
    //***************************************************************************
    function LightningStormDamagedEvent takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'A3A8') > 0 then
            call CNX(DETarget, 'A34I', 1, 0.6 + 0.1 * GetUnitAbilityLevel(DESource, 'A3A8'), 'B0H8')
        endif
    endfunction

    private function CastLightningStormDummy takes unit caster, unit target returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call UnitAddAbility(dummy, 'A3A8')
        call TGV(10)
        call SetUnitAbilityLevel(dummy, 'A3A8', GetUnitAbilityLevel(caster, 'A06V'))
        call IssueTargetOrderById(dummy, 852119, target)

        set dummy = null
    endfunction

    function LightningStormOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call CastLightningStormDummy(GetTriggerUnit(), GetSpellTargetUnit())
        endif
    endfunction

endscope
