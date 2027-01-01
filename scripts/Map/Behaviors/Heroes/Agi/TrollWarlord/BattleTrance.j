scope BattleTrance

    globals
        private integer s_level = 0
    endglobals

    private function ApplyTranceBuff takes nothing returns nothing
        local unit ally = GetEnumUnit()
        call CNX(ally, 'A0XE', s_level, 7, 'B00B')
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(ally), 'A0XE', false)
        set ally = null
    endfunction

    private function AllyHeroFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitIdType(GetUnitTypeId(candidate), UNIT_TYPE_HERO) and IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and IsNotAncientOrBear(candidate)
        set candidate = null
        return ok
    endfunction

    function BattleTranceOnSpellEffect takes nothing returns nothing
        local group enumGroup = AllocationGroup(287)
        set s_level = GetUnitAbilityLevel(GetTriggerUnit(), 'A1EJ')
        call GroupEnumUnitsInRange(enumGroup, 0, 0, 12000, Condition(function AllyHeroFilter))
        call ForGroup(enumGroup, function ApplyTranceBuff)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

endscope
