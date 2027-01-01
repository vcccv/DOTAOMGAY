scope DragonKnight

    globals
        constant integer HERO_INDEX_DRAGON_KNIGHT = 33
    endglobals

    function DragonKnightPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A0AR')
        call AddAbilityIDToPreloadQueue('QB0G')
        call SetAllPlayerAbilityUnavailable('A389')
    endfunction

endscope
