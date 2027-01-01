scope ManaBurn

    globals
        private constant integer MANA_BURN_ABILITY_ID = 'A1H5'
    endglobals

    private function ExecuteManaBurn takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real maxBurn = GetHeroInt(target, true) * (3 + .5 * GetUnitAbilityLevel(caster, MANA_BURN_ABILITY_ID))
        local integer burnedMana = IMinBJ(R2I(maxBurn), R2I(GetUnitState(target, UNIT_STATE_MANA)))

        call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) - burnedMana)
        call UnitDamageTargetEx(caster, target, 1, burnedMana)
        call CHX("MBUR", caster, target, 1, 1, 1, 1, .5)
        call CommonTextTag("-" + I2S(burnedMana), 3, target, .023, 82, 82, 255, 255)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\ManaBurn\\ManaBurnTarget.mdl", target, "chest"))

        set caster = null
        set target = null
    endfunction

    function ManaBurnOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ExecuteManaBurn()
        endif
    endfunction

endscope
