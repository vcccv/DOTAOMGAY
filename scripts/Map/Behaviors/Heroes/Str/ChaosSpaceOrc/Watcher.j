scope Watcher

    // 守望者 A43Y
    private function CountWatcher takes nothing returns boolean
        if GetUnitTypeId(GetFilterUnit())=='ushd' and IsUnitDeath(GetFilterUnit()) == false then
            set Q2 = Q2 -1
            return true
        endif
        return false
    endfunction

    function WatcherOnEnter takes unit u returns nothing
        local player p = GetOwningPlayer(u)
        local real x = GetUnitX(u)
        local real y = GetUnitY(u)
        local real a = GetUnitFacing(u)
        local group g
        local integer level = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'A43Y')
        local real time = 99999
        local unit u2 = null
        if GetUnitAbilityLevel(u,'BFig') == 1 then
            call KillUnit(u)
            call RemoveUnit(u)
            set Q2 = 1 + level * 2
            set g = AllocationGroup(482)
            call GroupEnumUnitsOfPlayer(g, p, Condition(function CountWatcher))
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
            set u = CreateUnit(p,'ushd', x, y, a)
            call SaveReal(HY, GetHandleId(u),'spwn', GetGameTime())
            set u = null
        endif
        set u2 = null
        set g = null
        set p = null
    endfunction

endscope
