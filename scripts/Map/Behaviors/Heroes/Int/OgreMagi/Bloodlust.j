scope Bloodlust

    //***************************************************************************
    //*
    //*  嗜血术
    //*
    //***************************************************************************
    function BloodlustOnSpellEffect takes nothing returns nothing
        local unit caster = GetSpellAbilityUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real duration = 30
        local real scale = 0.05 + 0.05 * level

        call AddUnitModelScalePercentByDuration(target, duration, scale, 'Bblo', HTKEY_SCALE_BLOODLUST_TRIGGER)

        set caster = null
        set target = null
    endfunction

    function BloodlustOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()

        call UnitAddPermanentAbility(owner, 'A083')
        call SetUnitAbilityLevel(owner, 'A083', GetUnitAbilityLevel(owner, 'A40B'))

        set owner = null
    endfunction

endscope
