scope Repel

    function RepelOnSpellEffect takes nothing returns nothing
        call UnitDispelDisarmBuff(GetSpellTargetUnit())
        call UnitDispelBuffs(GetSpellTargetUnit(), false)
    endfunction

endscope
