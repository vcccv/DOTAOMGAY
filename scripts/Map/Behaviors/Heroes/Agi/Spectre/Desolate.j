scope Desolate

    private function AllyFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitAlly(candidate, GetOwningPlayer(GetTriggerUnit())) and IsAliveNotStrucNotWard(candidate)
        set candidate = null
        return ok
    endfunction

    private function ExecuteDesolate takes unit attacker, unit target returns nothing
        local group enumGroup = AllocationGroup(391)
        local real damage = 20 * GetUnitAbilityLevel(attacker, 'P338')
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(target), GetUnitY(target), 275, Condition(function AllyFilter))
        call GroupRemoveUnit(enumGroup, target)
        if FirstOfGroup(enumGroup) == null then
            if IsUnitIllusion(attacker) or IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) == false then
                set damage = 10 * GetUnitAbilityLevel(attacker, 'P338')
                if GetUnitAbilityLevel(attacker, 'B06L') > 0 then
                    set damage = damage * .75
                endif
            endif
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayTarget.mdl", target, "overhead"))
            // 4275 为荒芜内置冷却键
            call StartTimedUnitFlag(attacker, 4275, .3)
            call UnitDamageTargetEx(attacker, target, 3, damage)
        endif
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

    function DesolateOnMeleeAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'P338') > 0 and (IsUnitIllusion(DESource) or IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER)) and not IsUnitBroken(DESource) and LoadInteger(HY, GetHandleId(DESource), 4275) != 1 and IsAliveNotStrucNotWard(DETarget) and DETarget != Roshan then
            call ExecuteDesolate(DESource, DETarget)
        endif
    endfunction

    function DesolateOnRangedAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'P338') > 0 and IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) == false and not IsUnitBroken(DESource) and LoadInteger(HY, GetHandleId(DESource), 4275) != 1 and IsAliveNotStrucNotWard(DETarget) and DETarget != Roshan then
            call ExecuteDesolate(DESource, DETarget)
        endif
    endfunction

    function DesolateOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("DesolateOnMeleeAttack", -1)
        call RegisterUnitAttackFunc("DesolateOnRangedAttack", 3)
    endfunction

endscope
