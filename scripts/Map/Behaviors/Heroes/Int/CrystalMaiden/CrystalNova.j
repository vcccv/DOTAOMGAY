scope CrystalNova

    function CrystalNovaOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local integer level = GetUnitAbilityLevel(caster, 'A1E9')
        local group g = AllocationGroup(156)
        local unit target
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 400, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        loop
            set target = FirstOfGroup(g)
        exitwhen target == null
            call UnitDamageTargetEx(caster, target, 1, 50 + 50 * level)
            call UnitAddAbilityToTimed(target, 'A3EO' - 1 + level, 1, 4.5, 'B386')
            call GroupRemoveUnit(g, target)
        endloop
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffect("war3mapImported\\IceNova.mdx", x, y))
        set caster = null
        set g = null
        set target = null
    endfunction

endscope
