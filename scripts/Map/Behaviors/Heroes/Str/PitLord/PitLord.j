
scope PitLord

    globals
        constant integer HERO_INDEX_PIT_LORD = 91
    endglobals

    function PitLordPreloadOnInit takes nothing returns nothing
        call PreloadUnit('h094')
        call PreloadUnit('h095')
        call PreloadUnit('h096')
    endfunction

endscope
