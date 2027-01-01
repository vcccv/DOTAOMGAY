scope WaningRift

    //***************************************************************************
    //*
    //*  新月之痕
    //*
    //***************************************************************************
    private function WaningRiftDamageEnumUnit takes nothing returns nothing
        call UnitDamageTargetEx(GetTriggerUnit(), GetEnumUnit(), 1, TempReal1)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\StaffOfPurification\\PurificationTarget.mdx", GetEnumUnit(), "chest"))
    endfunction

    function WaningRiftOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(197)
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local integer level = GetUnitAbilityLevel(caster, 'A0SC')
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)

        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Items\\StaffOfPurification\\PurificationCaster.mdx", x, y))
        call UnitAddPermanentAbility(dummy, 'A0SD')
        call SetUnitAbilityLevel(dummy, 'A0SD', level)
        call IssuePointOrderById(dummy, 852592, x, y)
        set TempReal1 = level * 60 + 40
        call GroupEnumUnitsInArea(g, x, y, 400, Condition(function DFX))
        call ForGroup(g, function WaningRiftDamageEnumUnit)
        call DeallocateGroup(g)

        set dummy = null
        set g = null
        set caster = null
    endfunction

endscope
