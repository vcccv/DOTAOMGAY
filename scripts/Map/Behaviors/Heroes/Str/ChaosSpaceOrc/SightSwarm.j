scope SightSwarm

    // 洞察虫群 A00T
    private function CountBeetle takes nothing returns boolean
        if (GetUnitTypeId(GetFilterUnit())=='u012' or GetUnitTypeId(GetFilterUnit())=='u013') and IsUnitDeath(GetFilterUnit()) == false then
            set Q2 = Q2 -1
            return true
        endif
        return false
    endfunction

    function SightSwarmOnEnter takes unit u returns nothing
        local player p = GetOwningPlayer(u)
        local real x = GetUnitX(u)
        local real y = GetUnitY(u)
        local real a = GetUnitFacing(u)
        local group g
        local integer level = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A00T')
        local real time = 99999
        local unit u2 = null
        if GetUnitAbilityLevel(u,'BFig') == 1 then
            call KillUnit(u)
            call RemoveUnit(u)
            set Q2 = 1 + level
            set g = AllocationGroup(481)
            call GroupEnumUnitsOfPlayer(g, p, Condition(function CountBeetle))
            if Q2 < 1 then
                loop
                    set u = FirstOfGroup(g)
                exitwhen u == null
                    if LoadReal(HY, GetHandleId(u),'spwn')< time then
                        set u2 = u
                        set time = LoadReal(HY, GetHandleId(u),'spwn')
                    endif
                    call GroupRemoveUnit(g, u)
                endloop
            endif
            call KillUnit(u2)
            call DeallocateGroup(g)
            set u = CreateUnit(p,'u012', x, y, a)
            call TriggerRegisterUnitEvent(UnitEventMainTrig, u, EVENT_UNIT_SPELL_EFFECT)
            if GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A0A8')> 0 then
                call UnitAddPermanentAbility(u,'A1HW')
            endif
            call SaveReal(HY, GetHandleId(u),'spwn', GetGameTime())
            set u = null
        endif
        set u2 = null
        set g = null
        set p = null
    endfunction

    // 甲虫的传染 A1HH
    function SightSwarmOnInfest takes nothing returns nothing
        local unit u = GetTriggerUnit()
        local real x = GetUnitX(u)
        local real y = GetUnitY(u)
        local unit d = CreateUnit(GetOwningPlayer(u),'e00E', x, y, 0)
        local group g = AllocationGroup(490)
        local unit u2
        call UnitAddAbility(d,'A1GG')
        if GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetTriggerPlayer())],'A0A8')> 0 then
            call SetUnitAbilityLevel(d,'A1GG', GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetTriggerPlayer())],'A0A8'))
        endif
        set TempUnit = u
        call GroupEnumUnitsInArea(g, x, y, 300, Condition(function FilterLivingEnemyNonStructureNonWard))
        loop
            set u2 = FirstOfGroup(g)
        exitwhen u2 == null
            call IssueTargetOrderById(d, 852668, u2)
            call GroupRemoveUnit(g, u2)
        endloop
        call DeallocateGroup(g)
        call KillUnit(u)
        call SetUnitAnimation(u, "death")
        call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Undead\\UndeadLargeDeathExplode\\UndeadLargeDeathExplode.mdl", x, y))
        set u = null
        set d = null
        set g = null
    endfunction
    function UrnaSwarmInfest takes nothing returns boolean
        if GetSpellAbilityId()=='A1HH' then
            call SightSwarmOnInfest()
        endif
        return false
    endfunction

endscope
