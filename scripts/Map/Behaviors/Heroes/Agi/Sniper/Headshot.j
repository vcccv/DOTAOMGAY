scope Headshot

    globals
        private constant integer HEADSHOT_PASSIVE_ID = 'P102'
        private constant integer HEADSHOT_SLOW_ABILITY_ID = 'A469'
        private constant integer HEADSHOT_SLOW_BUFF_ID = 'B469'
    endglobals

    function HeadshotOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, HEADSHOT_PASSIVE_ID) != 0 and not IsUnitBroken(DESource) and GetUnitPseudoRandom(DESource, HEADSHOT_PASSIVE_ID, 40) then
            call UnitAddAbilityToTimed(DETarget, HEADSHOT_SLOW_ABILITY_ID, 1, .5, HEADSHOT_SLOW_BUFF_ID)
            call UnitDamageTargetEx(DESource, DETarget, 2, 25 * GetUnitAbilityLevel(DESource, HEADSHOT_PASSIVE_ID) - 10)
        endif
    endfunction

    function HeadshotOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("HeadshotOnAttack", 2)
    endfunction

endscope
