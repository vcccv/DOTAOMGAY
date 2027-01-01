scope SplitShot

    globals
        private constant integer SPLIT_SHOT_ON_ABILITY_ID = 'A1C0'
        private constant integer SPLIT_SHOT_OFF_ABILITY_ID = 'A418'
    endglobals

    function SplitShotOffOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, SPLIT_SHOT_OFF_ABILITY_ID)

        call UnitRemoveAbility(caster, 'A09J')
        call UnitRemoveAbility(caster, 'A1ER')
        call UnitRemoveAbility(caster, 'A23F')
        call UnitRemoveAbility(caster, 'A417')
        call UnitRemoveAbility(caster, 'A419')
        call SetUnitAbilityLevel(caster, SPLIT_SHOT_ON_ABILITY_ID, level)
        call UnitRemoveBEimAbility(caster)

        set caster = null
    endfunction

    function SplitShotOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, SPLIT_SHOT_ON_ABILITY_ID)

        call UnitAddPermanentAbility(caster, 'A417')
        call SetUnitAbilityLevel(caster, 'A417', level)
        call UnitAddPermanentAbility(caster, 'A23F')
        call SetUnitAbilityLevel(caster, 'A09J', level)
        call UnitMakeAbilityPermanent(caster, true, 'A09J')
        call UnitAddPermanentAbility(caster, 'A1ER')
        call SetUnitAbilityLevel(caster, 'A1ER', level)
        call UnitAddPermanentAbility(caster, 'A419')
        call UnitRemoveBEimAbility(caster)

        set caster = null
    endfunction

endscope
