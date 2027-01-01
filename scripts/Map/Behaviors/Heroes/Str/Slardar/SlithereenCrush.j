
scope SlithereenCrush

    globals
        constant integer SKILL_INDEX_SLITHEREEN_CRUSH = GetHeroSKillIndexBySlot(HERO_INDEX_SLARDAR, 2)
    endglobals

    // 鱼人碎击
    function SlithereenCrushOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        local group g = AllocationGroup(387)
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local unit iter
        call UnitAddPermanentAbility(dummy, 'A0M9')
        call SetUnitAbilityLevel(dummy, 'A0M9', level)
        call IssueImmediateOrderById(dummy, 852096)
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 350, Condition(function FilterLivingEnemyNonStructureNonWard))
        loop
            set iter = FirstOfGroup(g)
            exitwhen iter == null
            call UnitDamageTargetEx(dummy, iter, 2, 50 * level)
            call CommonUnitAddStun(iter, .5 + level * 1. * .5, false)
            call GroupRemoveUnit(g, iter)
        endloop
        call DeallocateGroup(g)
        set caster = null
        set dummy = null
        set g = null
        set iter = null
    endfunction

endscope
