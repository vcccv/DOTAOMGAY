scope VampiricAura

    //***************************************************************************
    //*
    //*  吸血光环
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_VAMPIRIC_AURA = GetHeroSKillIndexBySlot(HERO_INDEX_SKELETON_KING, 2)
    endglobals

    private function ApplyLifesteal takes unit attacker, unit target returns nothing
        local integer level
        local real ratio

        if not IsUnitWard(target) and IsUnitIllusion(target) == false and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and IsUnitType(target, UNIT_TYPE_MECHANICAL) == false and IsUnitEnemy(attacker, GetOwningPlayer(target)) and (GetUnitAbilityLevel(attacker, 'BVA1') > 0 or GetUnitAbilityLevel(attacker, 'BVA2') > 0 or GetUnitAbilityLevel(attacker, 'BVA3') > 0 or GetUnitAbilityLevel(attacker, 'BVA4') > 0) and UnitAlive(attacker) then
            set level = GetUnitAbilityLevel(attacker, 'BVA1') + GetUnitAbilityLevel(attacker, 'BVA2') * 2 + GetUnitAbilityLevel(attacker, 'BVA3') * 3 + GetUnitAbilityLevel(attacker, 'BVA4') * 4
            set ratio = .1 + .05 * level
            call SetWidgetLife(attacker, GetWidgetLife(attacker) + GetEventDamage() * ratio)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\VampiricAura\\VampiricAuraTarget.mdl", attacker, "origin"))
        endif
    endfunction

    function VampiricAuraOnAttackHit takes nothing returns nothing
        call ApplyLifesteal(DESource, DETarget)
    endfunction

    function VampiricAuraOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("VampiricAuraOnAttackHit", 0)
        set EE = true
    endfunction

endscope
