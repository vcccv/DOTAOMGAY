scope CentaurReturn

    //***************************************************************************
    //*
    //*  反击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_CENTAUR_RETURN = GetHeroSKillIndexBySlot(HERO_INDEX_CENTAUR_WARCHIEF, 3)
    endglobals

    private function ApplyReturnDamage takes unit attacker, unit owner returns nothing
        local integer level = GetUnitAbilityLevel(owner, 'P123')
        local real damage = (14 + 2 * level) + (.18 + .12 * level) * GetHeroMaxAttributeValue(owner)

        call UnitDamageTargetEx(I_X(owner), attacker, 2, damage)
    endfunction

    function CentaurReturnOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DETarget, 'P123') > 0 and R_X(DESource) == false and not IsUnitWard(DESource) and not IsUnitBroken(DETarget) then
            call ApplyReturnDamage(DESource, DETarget)
        endif
    endfunction

    function CentaurReturnOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("CentaurReturnOnAttackHit", 0)
    endfunction

endscope
