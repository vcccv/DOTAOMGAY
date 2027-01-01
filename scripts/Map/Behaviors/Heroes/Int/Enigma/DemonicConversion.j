scope DemonicConversion

    function DemonicConversionOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local integer level = GetUnitAbilityLevel(caster, 'A180')
        local unit dummyCaster = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        local integer synergyLevel = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], 'A0A8')
        local integer summonAbilId = 'A17Z'
        call SetWidgetLife(target, 1)
        call UnitDamageTargetEx(caster, target, 2, 20)
        call UnitDamageTargetEx(caster, target, 1, 20)
        call UnitDamageTargetEx(caster, target, 3, 20)
        if synergyLevel == 1 then
            set summonAbilId = 'A3IU'
        elseif synergyLevel == 2 or synergyLevel == 3 then
            set summonAbilId = 'A3IV'
        elseif synergyLevel == 4 then
            set summonAbilId = 'A3IW'
        endif
        call UnitAddPermanentAbility(dummyCaster, summonAbilId)
        call SetUnitAbilityLevel(dummyCaster, summonAbilId, level)
        call IssueImmediateOrderById(dummyCaster, 852667)
        set caster = null
        set target = null
        set dummyCaster = null
    endfunction

    function DemonicConversionOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        if GetOwningPlayer(target) != SentinelPlayers[0] and GetOwningPlayer(target) != ScourgePlayers[0] and LoadInteger(SightDataHashTable, GetUnitTypeId(target), ExperienceHash) > 88 then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0CX'))
        endif
        set caster = null
        set target = null
    endfunction

endscope
