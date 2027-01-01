scope Synergy

    globals
        constant integer SKILL_INDEX_SYNERGY = GetHeroSKillIndexBySlot(HERO_INDEX_LONE_DRUID, 3)
    endglobals

    function Synergy_OnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local player ownerPlayer = GetOwningPlayer(owner)
        local integer level = GetUnitAbilityLevel(owner, 'A0A8')
        local group enumGroup = AllocationGroup(264)
        local unit spiritBear = GetUnitSummonedSpiritBear(owner)
        local unit first

        if spiritBear != null then
            call SetUnitMoveSpeed(spiritBear, GetUnitDefaultMoveSpeed(spiritBear) + 8 * level + GetPlayerTechCount(ownerPlayer, 'R000', false) * 10)
            if GetUnitAbilityLevel(spiritBear, 'A3IL') == 0 then
                call UnitAddPermanentAbility(spiritBear, 'A3IL')
            endif
            call SetUnitAbilityLevel(spiritBear, 'A3IL', level)
        endif
        set spiritBear = null

        call GroupEnumUnitsOfPlayer(enumGroup, ownerPlayer, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            if GetUnitAbilityLevel(first, 'A0KO') > 0 then
                call SetUnitMoveSpeed(first, GetUnitDefaultMoveSpeed(first) + 20 + 10 * level)
            endif
            if IsUnitFamiliarById(GetUnitTypeId(first)) then
                call RGX(first, level)
            endif
            call GroupRemoveUnit(enumGroup, first)
        endloop
        call SetPlayerTechResearched(ownerPlayer, 'Recb', level)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
        set owner = null
        set ownerPlayer = null
    endfunction

endscope
