scope Surge

    function SurgeOnSpellEffect takes nothing returns nothing
        call UnitAddAbilityToTimed(GetSpellTargetUnit(), 'A3KB', 1, 1.5 + 1.5 * GetUnitAbilityLevel(GetTriggerUnit(), 'A0R7'), 'B07W')
        call PlaySoundAtPosition(snd_Surge, GetUnitX(GetSpellTargetUnit()), GetUnitY(GetSpellTargetUnit()))
    endfunction

endscope
