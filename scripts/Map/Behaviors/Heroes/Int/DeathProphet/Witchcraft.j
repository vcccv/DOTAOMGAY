scope Witchcraft

    //***************************************************************************
    //*
    //*  巫术精研
    //*
    //***************************************************************************
    function WitchcraftOnSpellEffect takes nothing returns nothing
        local integer probability
        local unit caster = GetTriggerUnit()
        local ability spellAbility = GetSpellAbility()
        local integer level = GetUnitAbilityLevel(caster, 'A02C')
        local integer id = GetSpellAbilityId()

        if level != 0 and MHAbility_GetAbilityCustomLevelDataReal(spellAbility, GetUnitAbilityLevel(caster, id), ABILITY_LEVEL_DEF_DATA_COOLDOWN) > 0.5 then
            if IsUltimateSkill(id) then
                set probability = level * 5 - 5
            else
                set probability = level * 5 + 5
            endif
            // X8R = 有效技能
            if probability > 0 and not IsMetamorphosisSkill(id) and X8R(id) then
                if GetUnitPseudoRandom(caster, 'A02C', probability) or TEST_MODE then
                    call SetAbilityCooldownAbsolute(spellAbility, 0.5)
                    call CommonTextTag("傻了吧!爷还有!", 3.5, caster, 0.03, 255, 0, 0, 255)
                endif
            endif
        endif

        set caster = null
        set spellAbility = null
    endfunction

    function WitchcraftOnLearn takes nothing returns nothing
        call RegisterSpellEffectFunc("WitchcraftOnSpellEffect")
    endfunction

endscope
