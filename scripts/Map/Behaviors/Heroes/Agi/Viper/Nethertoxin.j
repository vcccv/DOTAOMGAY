scope Nethertoxin

    // Core Nethertoxin bonus damage helper (I5A / I6A / I7A) stays in war3map.j because
    // the autocast orb cast hook calls I7A directly before Heroes/_include is loaded.

    function NethertoxinOnAttack takes nothing returns nothing
        call I7A(DESource, DETarget)
    endfunction

    function NethertoxinOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("NethertoxinOnAttack", -2)
    endfunction

endscope
