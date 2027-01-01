scope HealingWard

    private function IsHealingWard takes nothing returns boolean
        local integer unitTypeId = GetUnitTypeId(GetSummonedUnit())
        return unitTypeId == 'o00C' or unitTypeId == 'o01G' or unitTypeId == 'o01H' or unitTypeId == 'o01I'
    endfunction

    private function OnSummon takes nothing returns nothing
        call SetUnitAbilityLevel(GetSummonedUnit(), 'A058', GetUnitAbilityLevel(GetSummoningUnit(), 'A047'))
    endfunction

    function HealingWardOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function IsHealingWard))
        call TriggerAddAction(trig, function OnSummon)
        set trig = null
    endfunction

endscope
