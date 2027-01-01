scope ConcussiveShot

    globals
        private constant integer HY_KEY_LEVEL = 0

        private unit nearestResult
    endglobals

    function ConcussiveShotOnMissileHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local real x = GetUnitX(MissileHitTargetUnit)
        local real y = GetUnitY(MissileHitTargetUnit)
        local unit dummyCaster = CreateUnit(GetOwningPlayer(TempUnit), 'e00E', x, y, 0)
        call UnitAddAbility(dummyCaster, 'A2IU')
        call SetUnitAbilityLevel(dummyCaster, 'A2IU', LoadInteger(HY, h, HY_KEY_LEVEL))
        call IssueImmediateOrderById(dummyCaster, 852096)
        set dummyCaster = null
    endfunction

    private function FindNearestTarget takes unit caster, group g returns unit
        local unit nearest = null
        local real bestDist = 99999
        local unit candidate = FirstOfGroup(g)
        call GroupRemoveUnit(g, candidate)
        loop
        exitwhen candidate == null
            if GetUnitDistanceEx(caster, candidate) < bestDist then
                set bestDist = GetUnitDistanceEx(caster, candidate)
                set nearest = candidate
            endif
            set candidate = FirstOfGroup(g)
            call GroupRemoveUnit(g, candidate)
        endloop
        set candidate = null
        set nearestResult = nearest
        set nearest = null
        return nearestResult
    endfunction

    function ConcussiveShotOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = null
        local group g = AllocationGroup(472)
        local trigger trig
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 1600, Condition(function D6X))
        set target = FindNearestTarget(caster, g)
        call DeallocateGroup(g)
        if target != null then
            set trig = LaunchMissileDummyById(caster, target, 'h0E6', "ConcussiveShotOnMissileHit", 800, false, true)
            call SaveInteger(HY, GetHandleId(trig), HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
            set trig = null
        endif
        set g = null
        set target = null
        set caster = null
    endfunction

endscope
