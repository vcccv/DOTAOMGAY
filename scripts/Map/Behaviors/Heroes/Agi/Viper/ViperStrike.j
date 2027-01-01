scope ViperStrike

    globals
        private constant integer VIPER_STRIKE_ABILITY_ID = 'A080'
        private constant integer VIPER_STRIKE_UPGRADED_ABILITY_ID = 'A1UZ'
        private constant integer DUMMY_STRIKE_ABILITY_ID = 'A3IF'
        private constant integer DUMMY_STRIKE_UPGRADED_ABILITY_ID = 'A3IG'
    endglobals

    function ViperStrikeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call UnitAddAbility(dummy, DUMMY_STRIKE_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, DUMMY_STRIKE_ABILITY_ID, GetUnitAbilityLevel(caster, VIPER_STRIKE_ABILITY_ID))
        call UnitRemoveAbility(target, 'BEsh')
        call UnitRemoveAbility(target, 'B0AQ')
        call IssueTargetOrderById(dummy, 852527, target)

        set caster = null
        set target = null
        set dummy = null
    endfunction

    function ViperStrikeUpgradedOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call UnitAddAbility(dummy, DUMMY_STRIKE_UPGRADED_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, DUMMY_STRIKE_UPGRADED_ABILITY_ID, GetUnitAbilityLevel(caster, VIPER_STRIKE_UPGRADED_ABILITY_ID))
        call UnitRemoveAbility(target, 'BEsh')
        call UnitRemoveAbility(target, 'B0AQ')
        call IssueTargetOrderById(dummy, 852527, target)

        set caster = null
        set target = null
        set dummy = null
    endfunction

endscope
