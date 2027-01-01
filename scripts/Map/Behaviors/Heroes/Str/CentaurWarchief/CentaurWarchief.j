scope CentaurWarchief

    globals
        constant integer HERO_INDEX_CENTAUR_WARCHIEF = 31
    endglobals

    function CentaurWarchiefPreloadOnInit takes nothing returns nothing
        local sound snd = CreateSound("abilities\\Spells\\Other\\Stampede\\StampedeCaster1.wav", false, false, false, 10, 10, "DefaultEAXON")
        call StartSound(snd)
        call KillSoundWhenDone(snd)
        set snd = null
    endfunction

endscope
