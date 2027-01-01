
scope ArcaneOrb

    globals
        constant integer SKILL_INDEX_ARCANE_ORB = GetHeroSKillIndexBySlot(HERO_INDEX_OBSIDIAN_DESTROYER, 1)
    endglobals

    private function ApplyArcaneOrb takes unit attacker, unit target, boolean fromIllusionOrOther returns nothing
        local real damage = .01 * (5 + GetUnitAbilityLevel(attacker, 'A0OI')) * (GetUnitState(attacker, UNIT_STATE_MANA) + 100)
        call UnitRemoveAbility(target, 'B06Y')
        if (IsUnitType(target, UNIT_TYPE_SUMMONED) or IsUnitIllusion(target)) and IsUnitSpiritBear(target) == false and CSX(target) == false then
            set damage = damage + 100 * GetUnitAbilityLevel(attacker, 'A0OI')
        endif
        call CommonTextTag("+" + I2S(R2I(damage)), 1, target, .023, 191, 64, 255, 216)
        call UnitDamageTargetEx(attacker, target, 3, damage)
        if fromIllusionOrOther == false and GetUnitPseudoRandom(attacker, 'P347', GetUnitAbilityLevel(attacker, 'P347') * 10) then
            call SetUnitState(attacker, UNIT_STATE_MANA, GetUnitState(attacker, UNIT_STATE_MANA) + .25 * GetUnitState(attacker, UNIT_STATE_MAX_MANA))
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\ReplenishManaCasterOverhead.mdl", attacker, "overhead"))
        endif
    endfunction

    // 奥术天球攻击命中回调
    function ArcaneOrbOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DETarget, 'B06Y') > 0 then
            call ApplyArcaneOrb(DESource, DETarget, LoadBoolean(HY, EO, 0))
        endif
    endfunction

    function ArcaneOrbOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ArcaneOrbOnAttackHit", 3)
    endfunction

endscope
