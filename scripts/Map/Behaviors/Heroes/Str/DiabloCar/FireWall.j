scope FireWall

    // 火墙 A451
    private function OnFlameTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit u = LoadUnitHandle(HY, h, 0)
        local integer level = LoadInteger(HY, h, 0)
        local group g
        local unit u2
        local real damageValue
        if IsUnitDeath(u) then
            call FlushChildHashtable(HY, h)
            call DestroyTimer(t)
        else
            set g = AllocationGroup(159)
            set TempUnit = u
            set damageValue =(level * 15+ 10.)/ 2.
            call GroupEnumUnitsInArea(g, GetUnitX(u), GetUnitY(u), 175, Condition(function FilterLivingEnemyNotMagicImmune))
            loop
                set u2 = FirstOfGroup(g)
            exitwhen u2 == null
                call GroupRemoveUnit(g, u2)
                if LoadInteger(HY, GetHandleId(u2),'frwl') != 1 then
                    call StartTimedUnitFlag(u2,'frwl', .49)
                    call UnitAddAbilityToTimed(u2,'A452', 1, 1,'B452')
                    call UnitDamageTargetEx(u, u2, 1, damageValue)
                endif
            endloop
            call DeallocateGroup(g)
        endif
        set u = null
        set g = null
        set t = null
    endfunction

    private function StartFlame takes unit d, integer level returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        call TimerStart(t, .5, true, function OnFlameTick)
        call SaveUnitHandle(HY, h, 0, d)
        call SaveInteger(HY, h, 0, level)
        set t = null
    endfunction

    function FireWallOnSpellEffect takes nothing returns nothing
        local unit u = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(u, GetSpellAbilityId())
        local unit dummyUnit
        local integer i = 0
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real LMR = 12
        loop
            set dummyUnit = CreateUnit(GetOwningPlayer(u),'ho03', x + 450 * Cos(LMR * i), y + 450 * Sin(LMR * i), 0)
            call StartFlame(dummyUnit, level)
            call UnitApplyTimedLife(dummyUnit,'BTLF', 5)
            call SetUnitX(dummyUnit, x + 450 * Cos( 15* i))
            call SetUnitY(dummyUnit, y + 450 * Sin( 15* i))
            set i = i + 1
        exitwhen i * LMR > 360
        endloop
        set u = null
        set dummyUnit = null
    endfunction

    function FireWallOnSpellCast takes nothing returns nothing
        call DestroyEffect(AddSpecialEffectTarget("Environment\\LargeBuildingFire\\LargeBuildingFire2.mdl", GetTriggerUnit(), "left hand"))
        call DestroyEffect(AddSpecialEffectTarget("Environment\\LargeBuildingFire\\LargeBuildingFire2.mdl", GetTriggerUnit(), "weapon"))
    endfunction

endscope
