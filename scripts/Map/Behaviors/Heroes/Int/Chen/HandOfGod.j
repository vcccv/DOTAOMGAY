scope HandOfGod

    //***************************************************************************
    //*
    //*  上帝之手
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_HAND_OF_GOD = GetHeroSKillIndexBySlot(HERO_INDEX_CHEN, 4)
    endglobals

    private function HandOfGodHeroFilter takes nothing returns boolean
        return IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and GetWidgetLife(GetFilterUnit()) > 1
    endfunction

    function HandOfGodOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0LT')
        local group g = AllocationGroup(143)
        local unit first
        local boolean hasScepter = false

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A1CS')
            set hasScepter = true
        endif

        call GroupEnumUnitsInRect(g, bj_mapInitialPlayableArea, Condition(function HandOfGodHeroFilter))
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            if IsUnitAlly(first, GetOwningPlayer(caster)) then
                if OYX(first) == false then
                    if hasScepter then
                        call SetWidgetLife(first, GetWidgetLife(first) + 0.3 * GetUnitState(caster, UNIT_STATE_MAX_LIFE))
                    endif
                    call SetWidgetLife(first, GetWidgetLife(first) + 100 + 200 * level)
                endif
                call DestroyEffect(AddSpecialEffectTargetUnitBJ("chest", first, "Abilities\\Spells\\Human\\Resurrect\\ResurrectTarget.mdl"))
            endif
            call GroupRemoveUnit(g, first)
        endloop
        call DeallocateGroup(g)

        set g = AllocationGroup(144)
        set bj_groupEnumOwningPlayer = GetOwningPlayer(caster)
        call GroupEnumUnitsInRect(g, GetWorldBounds(), filterGetUnitsInRectOfPlayer)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            if IsUnitType(first, UNIT_TYPE_HERO) == false and GetUnitTypeId(first) != 'n00C' then
                call SetWidgetLife(first, 99999999)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Resurrect\\ResurrectTarget.mdl", first, "chest"))
            endif
            call GroupRemoveUnit(g, first)
        endloop
        call DeallocateGroup(g)

        set g = null
        set caster = null
        set first = null
    endfunction

endscope
