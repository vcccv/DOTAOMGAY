scope HeartstopperAura

    //***************************************************************************
    //*
    //*  竭心光环
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_OWNER = 'A01N'
    endglobals

    private function HeartstopperAuraOnUpdate takes nothing returns nothing
        local integer h = GetHandleId(GetExpiredTimer())
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local group g = null
        local real x
        local real y
        local real area = 1200
        local unit first
        local integer level
        local real maxLife

        if UnitAlive(owner) and not IsUnitBroken(owner) then
            set g = AllocationGroup(366)
            set level = GetUnitAbilityLevel(owner, 'P302') + 1
            set x = GetUnitX(owner)
            set y = GetUnitY(owner)
            call GroupEnumUnitsInRange(g, x, y, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call GroupRemoveUnit(g, first)
                if UnitAlive(first) and IsUnitInRangeXY(first, x, y, area) and IsUnitEnemy(owner, GetOwningPlayer(first)) and IsAliveNotStrucNotWard(first) and IsNotAncientOrBear(first) then
                    set maxLife = GetUnitState(first, UNIT_STATE_MAX_LIFE)
                    call UnitDamageTargetEx(owner, first, 11, 0.003 * (level * 1.) * maxLife / 2)
                endif
            endloop
            call DeallocateGroup(g)
        endif

        set g = null
        set owner = null
    endfunction

    function HeartstopperAuraOnGet takes nothing returns nothing
        local timer t = CreateTimer()

        call TimerStart(t, 0.5, true, function HeartstopperAuraOnUpdate)
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, GetTriggerUnit())

        set t = null
    endfunction

endscope
