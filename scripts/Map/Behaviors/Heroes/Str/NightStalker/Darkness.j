scope Darkness

    globals
        private constant integer HY_KEY_CASTER_PLAYER = 0
        private constant integer HY_KEY_REMAINING = 0
    endglobals

    private function ApplyEnemyVisionReduction takes nothing returns nothing
        local unit target = GetEnumUnit()
        local real nightSight = 800
        local integer abilityId
        local integer sightTier = 0
        local integer sightBlocks

        if LoadInteger(SightDataHashTable, GetUnitTypeId(target), NightSightHash) > 0 then
            set nightSight = LoadInteger(SightDataHashTable, GetUnitTypeId(target), NightSightHash) * 1.
        endif
        if GetPlayerTechResearched(GetOwningPlayer(target), 'R00I', true) then
            set nightSight = 1800.
        endif
        set sightBlocks = R2I(nightSight / 128)
        if sightBlocks > 5 then
            set sightTier = IMinBJ(sightBlocks - 5, 8)
        endif
        if sightTier > 0 then
            set abilityId = 'DRK0' - 1 + sightTier
            if GetUnitAbilityLevel(target, abilityId) == 0 then
                call UnitRemoveAbility(target, 'DRK0')
                call UnitRemoveAbility(target, 'DRK1')
                call UnitRemoveAbility(target, 'DRK2')
                call UnitRemoveAbility(target, 'DRK3')
                call UnitRemoveAbility(target, 'DRK4')
                call UnitRemoveAbility(target, 'DRK5')
                call UnitRemoveAbility(target, 'DRK6')
                call UnitRemoveAbility(target, 'DRK7')
                call UnitAddPermanentAbility(target, abilityId)
            endif
        endif

        set target = null
    endfunction

    private function RemoveEnemyVisionReduction takes nothing returns nothing
        local unit target = GetEnumUnit()
        if GetUnitAbilityLevel(target, 'DRK0') > 0 or GetUnitAbilityLevel(target, 'DRK1') > 0 or GetUnitAbilityLevel(target, 'DRK2') > 0 or GetUnitAbilityLevel(target, 'DRK3') > 0 or GetUnitAbilityLevel(target, 'DRK4') > 0 or GetUnitAbilityLevel(target, 'DRK5') > 0 or GetUnitAbilityLevel(target, 'DRK6') > 0 or GetUnitAbilityLevel(target, 'DRK7') > 0 then
            call UnitRemoveAbility(target, 'DRK0')
            call UnitRemoveAbility(target, 'DRK1')
            call UnitRemoveAbility(target, 'DRK2')
            call UnitRemoveAbility(target, 'DRK3')
            call UnitRemoveAbility(target, 'DRK4')
            call UnitRemoveAbility(target, 'DRK5')
            call UnitRemoveAbility(target, 'DRK6')
            call UnitRemoveAbility(target, 'DRK7')
        endif
        set target = null
    endfunction

    private function OnVisionReductionTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local player casterPlayer = LoadPlayerHandle(HY, h, HY_KEY_CASTER_PLAYER)
        local real remaining = LoadReal(HY, h, HY_KEY_REMAINING) - 0.5
        local group allEnemies = AllocationGroup(371)
        local group playerUnits = AllocationGroup(372)
        local player candidatePlayer
        local integer i = 0

        loop
            set candidatePlayer = Player(i)
            if IsPlayerEnemy(casterPlayer, candidatePlayer) then
                call GroupEnumUnitsOfPlayer(playerUnits, candidatePlayer, null)
                call GroupAddGroup(playerUnits, allEnemies)
            endif
            set i = i + 1
        exitwhen i > 15
        endloop
        call SaveReal(HY, h, HY_KEY_REMAINING, remaining)
        set TempPlayer = casterPlayer
        if remaining > 0 then
            call ForGroup(allEnemies, function ApplyEnemyVisionReduction)
        else
            call ForGroup(allEnemies, function RemoveEnemyVisionReduction)
        endif
        if remaining < -20 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif
        call DeallocateGroup(allEnemies)
        call DeallocateGroup(playerUnits)

        set allEnemies = null
        set playerUnits = null
        set casterPlayer = null
        set candidatePlayer = null
        set t = null
        return false
    endfunction

    private function StartVisionReduction takes unit caster, real duration returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, .5, true)
        call TriggerAddCondition(t, Condition(function OnVisionReductionTick))
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(caster))
        call SaveReal(HY, h, HY_KEY_REMAINING, duration)

        set t = null
    endfunction

    function DarknessOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real duration = 50.
        local unit dummy = CreateUnit(SentinelPlayers[1], 'e00E', 0, 0, 0)

        call YHR(duration, false)
        call UnitAddAbility(dummy, 'A1T6')
        call IssueImmediateOrderById(dummy, 852621)
        if Mode__BalanceOff then
            call StartVisionReduction(caster, duration)
        endif

        set dummy = null
        set caster = null
    endfunction

endscope
