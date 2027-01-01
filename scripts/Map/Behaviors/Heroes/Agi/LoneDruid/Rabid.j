scope Rabid

    private function SpiritBearFilter takes nothing returns boolean
        local integer unitTypeId = GetUnitTypeId(GetFilterUnit())
        return unitTypeId == 'n01G' or unitTypeId == 'n01C' or unitTypeId == 'n018' or unitTypeId == 'n004'
    endfunction

    function RabidOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit spiritBear
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local group enumGroup = AllocationGroup(263)
        call GroupEnumUnitsOfPlayer(enumGroup, GetOwningPlayer(caster), Condition(function SpiritBearFilter))
        set spiritBear = FirstOfGroup(enumGroup)
        call DeallocateGroup(enumGroup)
        call UnitAddPermanentAbility(dummy, 'A0AE')
        call SetUnitAbilityLevel(dummy, 'A0AE', level)
        call IssueTargetOrderById(dummy, 852101, caster)
        if spiritBear != null and UnitAlive(spiritBear) then
            call IssueTargetOrderById(dummy, 852101, spiritBear)
        endif
        set enumGroup = null
        set caster = null
        set spiritBear = null
        set dummy = null
    endfunction

endscope
