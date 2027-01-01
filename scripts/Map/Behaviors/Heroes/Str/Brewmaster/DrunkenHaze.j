scope DrunkenHaze

    function DrunkenHazeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local group g = null
        local unit candidate = null
        local integer buffAbilityId = GetUnitAbilityLevel(caster, GetSpellAbilityId()) - 1 + 'A3PR'
        if UnitHasSpellShield(target) then
            set caster = null
            set target = null
            return
        endif
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\StrongDrink\\BrewmasterMissile.mdl", target, "origin"))
        set TempUnit = caster
        set g = AllocationGroup(319)
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 200, Condition(function FilterLivingEnemyNotMagicImmune))
        loop
            set candidate = FirstOfGroup(g)
        exitwhen candidate == null
            call GroupRemoveUnit(g, candidate)
            if IsHeroUnitId(GetUnitTypeId(candidate)) then
                call UnitAddAbilityToTimed(candidate, buffAbilityId, 1, 8., 'BNdh')
            else
                call UnitAddAbilityToTimed(candidate, buffAbilityId, 1, 12., 'BNdh')
            endif
        endloop
        call DeallocateGroup(g)
        call EnableAttackEffectByTime(8, 13)
        set g = null
        set caster = null
        set target = null
    endfunction

endscope
