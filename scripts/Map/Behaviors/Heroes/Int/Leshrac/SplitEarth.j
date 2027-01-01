scope SplitEarth

    //***************************************************************************
    //*
    //*  撕裂大地
    //*
    //***************************************************************************
    function SplitEarthOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local location targetLoc = GetSpellTargetLoc()
        local unit dummy = CreateUnitAtLoc(GetOwningPlayer(caster), 'e00E', targetLoc, 0)

        call UnitAddAbility(dummy, 'A06W')
        call SetUnitAbilityLevel(dummy, 'A06W', GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        if IssuePointOrderByIdLoc(dummy, 852224, targetLoc) == false then
            call IssuePointOrderByIdLoc(dummy, 852232, targetLoc)
        endif
        call CreateTimedPointEffect("Abilities\\Spells\\Orc\\EarthQuake\\EarthQuakeTarget.mdl", GetLocationX(targetLoc), GetLocationY(targetLoc), 2)
        call TerrainDeformationRippleBJ(0.3, false, targetLoc, 0, 300, 100, 0.4, 20)
        call RemoveLocation(targetLoc)

        set targetLoc = null
        set dummy = null
        set caster = null
    endfunction

endscope
