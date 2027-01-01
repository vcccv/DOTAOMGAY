scope ConjureImage

    function ConjureImageOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A0H4')
        local integer bonusAbilId = 'A275' + level
        if level == 1 then
            call UnitAddPermanentAbility(owner, 'A33N')
        else
            call UnitSetAbilityLevelWhenAlive(owner, 'A33N', level)
            call UnitRemoveAbility(owner, bonusAbilId - 1)
        endif
        call UnitAddPermanentAbility(owner, bonusAbilId)
        set owner = null
    endfunction

    function ConjureImageOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real angle = GetUnitFacing(caster) * bj_DEGTORAD
        local real offset = GetUnitCollisionSize(caster) * 0.5 + 64.
        local real x = GetUnitX(caster) + offset * Cos(angle)
        local real y = GetUnitY(caster) + offset * Sin(angle)
        local unit illusion
        local real damageDealt = 0.2 + 0.1 * level
        local real damageTaken = 3.0
        local real duration = 32.

        if not IsUnitType(caster, UNIT_TYPE_MELEE_ATTACKER) then
            set damageDealt = 0.1 + 0.1 * level
            set damageTaken = 3.5
            call MHAbility_SetAbilityCustomLevelDataReal(GetSpellAbility(), level, ABILITY_LEVEL_DEF_DATA_COOLDOWN, 20.)
        else
            call MHAbility_SetAbilityCustomLevelDataReal(GetSpellAbility(), level, ABILITY_LEVEL_DEF_DATA_COOLDOWN, 16.)
        endif
        set illusion = CreateIllusion(GetOwningPlayer(caster), caster, damageDealt, damageTaken, x, y, 'Btbi', duration)
        call SetUnitVertexColor(illusion, 150, 150, 150, 200)

        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIil\\AIilTarget.mdl", illusion, "origin"))

        set illusion = null
        set caster = null
    endfunction

endscope
