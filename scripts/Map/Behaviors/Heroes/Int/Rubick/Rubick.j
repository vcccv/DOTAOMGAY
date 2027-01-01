scope Rubick

    globals
        constant integer HERO_INDEX_RUBICK = 53
    endglobals

    function RubickPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A282')
    endfunction

endscope
