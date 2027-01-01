scope Purification

    private function IsValidTarget takes nothing returns boolean
        return IsAliveNotStrucNotWard(GetFilterUnit()) and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(TempUnit))
    endfunction

    function PurificationOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(242)
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real amount = 90 * GetUnitAbilityLevel(caster, 'A08N')
        local unit candidate
        if GetWidgetLife(target) > 1 and OYX(target) == false then
            call SetWidgetLife(target, GetWidgetLife(target) + amount)
        endif
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 260, Condition(function IsValidTarget))
        loop
            set candidate = FirstOfGroup(g)
        exitwhen candidate == null
            call UnitDamageTargetEx(caster, candidate, 3, amount)
            call GroupRemoveUnit(g, candidate)
        endloop
        call DeallocateGroup(g)
        set target = null
        set caster = null
        set candidate = null
        set g = null
    endfunction

endscope
