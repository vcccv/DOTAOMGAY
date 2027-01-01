
scope Kunkka

    globals
        constant integer HERO_INDEX_KUNKKA = 46
    endglobals

    function KunkkaPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A11L')
    endfunction

endscope
