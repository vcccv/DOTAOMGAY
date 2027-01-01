scope PlagueWard

    globals
        private rect s_noBlockRect = null
    endglobals

    private function OnWardDeath takes nothing returns boolean
        call ShowUnit(GetTriggerUnit(), false)
        call DestroyTrigger(GetTriggeringTrigger())
        return false
    endfunction

    private function OnSummon takes nothing returns boolean
        local integer unitTypeId = GetUnitTypeId(GetSummonedUnit())
        local integer level
        local trigger trig
        local unit ward
        local unit ownerHero
        if unitTypeId == 'o00T' or unitTypeId == 'o00U' or unitTypeId == 'o00V' or unitTypeId == 'o00W' then
            set ward = GetSummonedUnit()
            set trig = CreateTrigger()
            call TriggerRegisterUnitEvent(trig, ward, EVENT_UNIT_DEATH)
            call TriggerAddCondition(trig, Condition(function OnWardDeath))
            set trig = null
            set level = unitTypeId - 'o00T'
            if level > 0 then
                call UnitAddPermanentAbility(ward, 'QVEN')
                call SetUnitAbilityLevel(ward, 'QVEN', level)
            endif
            if RectContainsUnit(s_noBlockRect, ward) then
                call UnitAddAbility(ward, 'Aeth')
            endif
            set ownerHero = PlayerHeroes[GetPlayerId(GetOwningPlayer(ward))]
            if GetUnitAbilityLevel(ownerHero, 'A0A8') > 0 then
                call UnitAddPermanentAbilitySetLevel(ward, 'A3JB', GetUnitAbilityLevel(ownerHero, 'A0A8'))
            endif
            set ownerHero = null
            set ward = null
        endif
        return false
    endfunction

    function PlagueWardOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function OnSummon))
        set trig = null
        set s_noBlockRect = Rect(-1104, -7248, -1474, -6668)
    endfunction

endscope
