scope Impetus

    //***************************************************************************
    //*
    //*  推进
    //*
    //***************************************************************************
    function ImpetusOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitAddAttackRangeBonus(owner, 190.)
        set owner = null
    endfunction

    function ImpetusOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitReduceAttackRangeBonus(owner, 190.)
        set owner = null
    endfunction

    private function DealImpetusDamage takes unit attacker, unit target returns nothing
        local real clampedDist = RMinBJ(GetDistanceBetween(GetUnitX(target), GetUnitY(target), GetUnitX(attacker), GetUnitY(attacker)), 2500)
        local integer level = GetUnitAbilityLevel(attacker, 'A0DY') + GetUnitAbilityLevel(attacker, 'A1WB')
        local real damage = (0.1 + 0.05 * level) * clampedDist

        call UnitRemoveAbility(target, 'B03U')
        call CommonTextTag("+" + I2S(R2I(damage)), 1, target, 0.023, 3, 216, 216, 216)
        call UnitDamageTargetEx(attacker, target, 7, damage)
    endfunction

    function ImpetusOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DETarget, 'B03U') > 0 then
            call DealImpetusDamage(DESource, DETarget)
        endif
    endfunction

    function ImpetusOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ImpetusOnAttack", 3)
    endfunction

endscope
