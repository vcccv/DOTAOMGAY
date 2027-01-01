scope GoblinShredder

    globals
        constant integer HERO_INDEX_GOBLIN_SHREDDER = 57
    endglobals

    function GoblinShredderPreloadOnInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A2DV')
    endfunction

endscope
