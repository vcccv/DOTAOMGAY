
scope Juxtapose

    globals
        constant integer SKILL_INDEX_JUXTAPOSE = GetHeroSKillIndexBySlot(HERO_INDEX_PHANTOM_LANCER, 4)

        private integer enumIllusionCount = 0
    endglobals

    private function OnCountIllusionFilter takes nothing returns boolean
        if (GetUnitAbilityLevel(GetFilterUnit(), 'B03B') > 0 or GetUnitAbilityLevel(GetFilterUnit(), 'P084') > 0) and IsUnitDeath(GetFilterUnit()) == false then
            set enumIllusionCount = enumIllusionCount + 1
        endif
        return false
    endfunction

    private function TrySpawnIllusion takes unit attacker returns nothing
        local group g = AllocationGroup(246)
        local integer roll = GetRandomInt(1, 100)
        local integer level = GetUnitAbilityLevel(attacker, 'P083')
        local unit dummy
        local integer maxIllusions = 3 + 2 * level
        local integer heroChance = 35 + 5 * level
        set enumIllusionCount = 0
        call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(attacker), Condition(function OnCountIllusionFilter))
        call DeallocateGroup(g)
        if enumIllusionCount < maxIllusions then
            if IsUnitIllusion(attacker) == false and roll <= heroChance then
                set dummy = CreateUnit(GetOwningPlayer(attacker), 'e00E', GetUnitX(attacker), GetUnitY(attacker), 0)
                call UnitAddPermanentAbility(dummy, 'A0DD')
                call IssueTargetOrderById(dummy, 852274, attacker)
            endif
            if IsUnitIllusion(attacker) and roll <= 8 then
                set dummy = CreateUnit(GetOwningPlayer(attacker), 'e00E', GetUnitX(attacker), GetUnitY(attacker), 0)
                call UnitAddPermanentAbility(dummy, 'A0DD')
                call SetUnitAbilityLevel(dummy, 'A0DD', 2)
                call IssueTargetOrderById(dummy, 852274, attacker)
            endif
        endif
        set g = null
        set dummy = null
    endfunction

    // 并列攻击命中回调
    function JuxtaposeOnAttackHit takes nothing returns nothing
        if (GetUnitAbilityLevel(DESource, 'P083') > 0 or GetUnitAbilityLevel(DESource, 'B03B') > 0 or GetUnitAbilityLevel(DESource, 'B03A') > 0) and not IsUnitBroken(DESource) and IsUnitType(DETarget, UNIT_TYPE_STRUCTURE) == false and IsUnitEnemy(DETarget, GetOwningPlayer(DESource)) then
            call TrySpawnIllusion(DESource)
        endif
    endfunction

    function JuxtaposeOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("JuxtaposeOnAttackHit", 0)
    endfunction

endscope
