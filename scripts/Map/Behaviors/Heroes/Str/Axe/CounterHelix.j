
scope CounterHelix

    globals
        constant integer SKILL_INDEX_COUNTER_HELIX = GetHeroSKillIndexBySlot(HERO_INDEX_AXE, 3)
    endglobals

    private function SpinHelix takes unit owner returns nothing
        local integer level = GetUnitAbilityLevel(owner, 'P327')
        local real damage = level * 35 + 65
        local real x = GetUnitX(owner)
        local real y = GetUnitY(owner)
        local real area = 275.

        init_group_variable()

        call StartUnitAbilityCooldown(owner, HeroSkill_BaseId[SKILL_INDEX_COUNTER_HELIX])

        start_group_enum(x, y, area)
        if IsUnitInRangeXY(first, x, y, area) and IsUnitAlive(first) and IsUnitEnemy(owner, GetOwningPlayer(first)) /*
            */ and not IsUnitWard(first) and not IsUnitStructure(first) then
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", first, "origin"))
            call UnitDamageTargetEx(owner, first, 2, damage)
        endif
        end_group_enum()

        if GetUnitTypeId(owner) != 'Nbbc' and GetUnitTypeId(owner) != 'Opgh' then
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\SpinFX3.mdx", owner, "origin"))
        else
            call SetUnitAnimation(owner, "spin")
        endif
        call BAX(owner, .6)
    endfunction

    private function CheckCounterHelix takes unit attacker, unit owner returns nothing
        if GetUnitAbilityLevel(owner, 'B03P') > 0 and not IsUnitType(attacker, UNIT_TYPE_STRUCTURE) /*
            */ and not (IsUnitType(attacker, UNIT_TYPE_MECHANICAL) and not IsUnitWard(attacker) or IsUnitDefenseTypeFort(attacker)) /*
            */ and IsUnitEnemy(attacker, GetOwningPlayer(owner)) and GetUnitAbilityLevel(owner, 'A1HX') == 0 /*
            */ and not IsUnitBroken(owner) and GetUnitAbilityCooldownRemaining(owner, HeroSkill_BaseId[SKILL_INDEX_COUNTER_HELIX]) == 0. /*
            */ and GetUnitPseudoRandom(owner, 'B03P', 20) then
            call SpinHelix(owner)
        endif
    endfunction

    // 反击螺旋受击回调
    function CounterHelixOnAttacked takes nothing returns nothing
        call CheckCounterHelix(DESource, DETarget)
    endfunction

    function CounterHelixOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("CounterHelixOnAttacked", -1)
    endfunction

endscope
