
scope Phoenix

    globals
        constant integer HERO_INDEX_PHOENIX = 51
    endglobals

    function PhoenixPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A1ZT')
    endfunction

endscope
