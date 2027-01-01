scope LucentBeam

    globals
        private constant integer LUCENT_BEAM_ABILITY_ID = 'A042'
        private constant integer DUMMY_BEAM_ABILITY_ID = 'A3IE'
    endglobals

    function LucentBeamOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call UnitAddAbility(dummy, DUMMY_BEAM_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, DUMMY_BEAM_ABILITY_ID, GetUnitAbilityLevel(caster, LUCENT_BEAM_ABILITY_ID))
        call IssueTargetOrderById(dummy, 852231, GetSpellTargetUnit())

        set caster = null
        set dummy = null
    endfunction

endscope
