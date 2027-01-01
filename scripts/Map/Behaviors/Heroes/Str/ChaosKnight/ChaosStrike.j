scope ChaosStrike

    //***************************************************************************
    //*
    //*  混沌一击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_CHAOS_STRIKE = GetHeroSKillIndexBySlot(HERO_INDEX_CHAOS_KNIGHT, 3)
    endglobals

    private function TryTriggerCrit takes unit attacker, unit target, real damage returns nothing
        local real mult = 0

        if GetUnitPseudoRandom(attacker, 'P431', 15) then
            set mult = .75 + .5 * GetUnitAbilityLevel(attacker, 'P431')
        endif
        if mult != 0 then
            call TKA(attacker, target, mult, damage)
            call H5I(target)
        endif
    endfunction

    function ChaosStrikeOnAttackHit takes nothing returns nothing
        if not IsUnitBroken(DESource) and LoadBoolean(HY, EO, 11) == false and LoadBoolean(HY, EO, 12) == false and LoadBoolean(HY, EO, 14) then
            if GetUnitAbilityLevel(DESource, 'P431') > 0 then
                call TryTriggerCrit(DESource, DETarget, DEDamage)
            endif
        endif
    endfunction

    function ChaosStrikeOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ChaosStrikeOnAttackHit", 0)
    endfunction

endscope
