scope Poof

    globals
        private real enumDamage
    endglobals

    private function IsOwnIllusion takes unit candidate returns boolean
        return IsUnitIllusion(candidate) and GetWidgetLife(candidate) > .5 and GetOwningPlayer(candidate) == GetOwningPlayer(GetTriggerUnit())
    endfunction

    private function IsOwnIllusionFilter takes nothing returns boolean
        return IsOwnIllusion(GetFilterUnit())
    endfunction

    private function OnEnumDamage takes nothing returns nothing
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Feedback\\ArcaneTowerAttack.mdl", GetEnumUnit(), "origin"))
        call UnitDamageTargetEx(GetTriggerUnit(), GetEnumUnit(), 1, enumDamage)
    endfunction

    function PoofOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real tx
        local real ty
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local group g
        local boolean hasDest = false
        if target != null and IsOwnIllusion(target) then
            set hasDest = true
        else
            set g = AllocationGroup(350)
            call GroupEnumUnitsInRange(g, 0, 0, 999999, Condition(function IsOwnIllusionFilter))
            call GroupAddUnit(g, caster)
            set target = GetClosestUnitInGroup(g, GetSpellTargetX(), GetSpellTargetY())
            call DeallocateGroup(g)
            set hasDest = target != null
        endif
        if hasDest then
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Other\\ToonBoom\\ToonBoom.mdl", sx, sy))
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Other\\ToonBoom\\ToonBoom.mdl", tx, ty))
            call SetUnitX(caster, tx)
            call SetUnitY(caster, ty)
            set enumDamage = 60 + GetUnitAbilityLevel(GetTriggerUnit(), 'A0N8') * 40
            set g = AllocationGroup(351)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, sx, sy, 375, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnEnumDamage)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, tx, ty, 375, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnEnumDamage)
            call DeallocateGroup(g)
        endif
        set g = null
        set caster = null
        set target = null
    endfunction

endscope
