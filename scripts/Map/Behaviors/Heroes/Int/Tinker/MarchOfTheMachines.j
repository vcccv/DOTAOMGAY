scope MarchOfTheMachines

    // 机器人的进军（由 DamageSystem.j 直接调用）
    function MarchOfTheMachinesDamagedEvent takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'A05F') > 0 then
            call UnitDamageTargetEx(PlayerHeroes[DamagedEventSourcePlayerId], DETarget, 7, GetUnitAbilityLevel(DESource, 'A05F') * 8 + 8)
        endif
    endfunction

    function MarchOfTheMachinesOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real facingDeg = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), x, y)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        local integer i = 0
        local real a = 0
        local real offset = 0
        local boolean wasWalkable = false
        local boolean ordered = false
        call TGV(10)
        call UnitAddAbility(dummy, 'A05F')
        call SetUnitAbilityLevel(dummy, 'A05F', GetUnitAbilityLevel(caster, 'A0BQ'))
        set x = x + 10 * Cos(bj_DEGTORAD * facingDeg)
        set y = y + 10 * Sin(bj_DEGTORAD * facingDeg)
        loop
            set wasWalkable = IsTerrainPathable(x + offset * Cos(a), y + offset * Sin(a), PATHING_TYPE_WALKABILITY) == false
            if wasWalkable == false then
                call SetTerrainPathable(x + offset * Cos(a), y + offset * Sin(a), PATHING_TYPE_WALKABILITY, true)
            endif
            set ordered = IssuePointOrderById(dummy, 852593, x + offset * Cos(a), y + offset * Sin(a))
            if wasWalkable == false then
                call SetTerrainPathable(x + offset * Cos(a), y + offset * Sin(a), PATHING_TYPE_WALKABILITY, false)
            endif
        exitwhen ordered or i > 40
            set i = i + 1
            set offset = offset + 10
        endloop
        set caster = null
        set dummy = null
    endfunction

endscope
