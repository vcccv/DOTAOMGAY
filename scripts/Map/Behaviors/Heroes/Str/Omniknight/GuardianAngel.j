scope GuardianAngel

    globals
        private constant integer HY_KEY_CASTER = 0
    endglobals

    private function IsOutOfRangeAlly takes nothing returns boolean
        return IsUnitAlly(GetFilterUnit(), GetOwningPlayer(TempUnit)) and GetUnitAbilityLevel(GetFilterUnit(), 'B00G') > 0 and GetUnitDistanceEx(GetFilterUnit(), TempUnit) > 2000
    endfunction

    private function OnDelayedCheck takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local unit caster = LoadUnitHandle(HY, GetHandleId(tm), HY_KEY_CASTER)
        local group g = AllocationGroup(243)
        local unit ally
        set TempUnit = caster
        call GroupEnumUnitsInRange(g, 0, 0, 12000, Condition(function IsOutOfRangeAlly))
        loop
            set ally = FirstOfGroup(g)
        exitwhen ally == null
            call UnitRemoveAbility(ally, 'B00G')
            call GroupRemoveUnit(g, ally)
        endloop
        call DeallocateGroup(g)
        call FlushChildHashtable(HY, GetHandleId(tm))
        call DestroyTimer(tm)
        set ally = null
        set caster = null
        set tm = null
        set g = null
    endfunction

    function GuardianAngelUpgradedOnSpellEffect takes nothing returns nothing
        local timer tm
        if IsUnitHaveRearmAbility(GetTriggerUnit()) then
            set tm = CreateTimer()
            call TimerStart(tm, 0, false, function OnDelayedCheck)
            call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_CASTER, GetTriggerUnit())
        endif
        set tm = null
    endfunction

endscope
