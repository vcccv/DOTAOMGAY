scope AnteUp

    // 下注 A44U
    private function ApplyWager takes nothing returns nothing
        local unit whichUnit = GetTriggerUnit()
        local unit targetUnit = GetSpellTargetUnit()
        local real damageValue = GetPlayerState(GetOwningPlayer(targetUnit), PLAYER_STATE_RESOURCE_GOLD)*(GetUnitAbilityLevel(whichUnit,'A44U')* .05 + .15)
        call UnitDamageTargetEx(whichUnit, targetUnit, 1, damageValue)
        call CommonTextTag("+" + I2S(R2I(damageValue)), 1, targetUnit, .03, 255, 200, 0, 255)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\ResourceItems\\ResourceEffectTarget.mdl", targetUnit, "origin"))
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Other\\ToonBoom\\ToonBoom.mdl", targetUnit, "origin"))
        set whichUnit = null
        set targetUnit = null
    endfunction

    function AnteUpOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyWager()
        endif
    endfunction

endscope
