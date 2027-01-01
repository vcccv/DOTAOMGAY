scope FireShow

    // 火焰秀 A45B
    private function TryFireShow takes nothing returns nothing
        local group g
        local unit u
        local real a
        local integer level
        local real damageValue = 0
        local integer probability
        local real x
        local real y
        set level = GetUnitAbilityLevel(DESource,'A455')
        if IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) then
            set probability = level * 5 + 20
        else
            set probability = level * 5 + 5
        endif
        if GetUnitPseudoRandom(DESource,'A455', probability) then
            set a = AngleBetweenUnit(DESource, DETarget)
            set g = AllocationGroup(163)
            set TempUnit = DESource
            set x = GetUnitX(DETarget) + 250* Cos(a * bj_DEGTORAD)
            set y = GetUnitY(DETarget) + 250* Sin(a * bj_DEGTORAD)
            call GroupEnumUnitsInArea(g, x, y, 250, Condition(function FilterLivingEnemyNonStructureNonWard))
            call GroupAddUnit(g, DETarget)
            if IsUnitType(DETarget, UNIT_TYPE_HERO) then
                set damageValue = GetHeroStr(DETarget, true) + GetHeroAgi(DETarget, true) + GetHeroInt(DETarget, true) + GetHeroStr(DESource, true) + GetHeroAgi(DESource, true) + GetHeroInt(DESource, true)
                set damageValue = damageValue / 2
            else
                set damageValue = GetHeroStr(DESource, true) + GetHeroAgi(DESource, true) + GetHeroInt(DESource, true)
            endif
            call KillUnit(CreateUnit(GetOwningPlayer(DESource),'h02I', GetUnitX(DETarget), GetUnitY(DETarget), 0))
            loop
                set u = FirstOfGroup(g)
            exitwhen u == null
                call DestroyEffect(AddSpecialEffectTarget("Environment\\LargeBuildingFire\\LargeBuildingFire2.mdl", u, "origin"))
                call UnitDamageTargetEx(DESource, u, 1, damageValue)
                call GroupRemoveUnit(g, u)
            endloop
            call DeallocateGroup(g)
            set g = null
            set u = null
        endif
    endfunction

    function FireShowOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource,'A455')> 0 and not IsUnitBroken(DESource) then
            call TryFireShow()
        endif
    endfunction

    function FireShowOnInit takes nothing returns nothing
        call RegisterUnitAttackFunc("FireShowOnAttack", 3)
    endfunction

endscope
