scope LightStrikeArray

    //***************************************************************************
    //*
    //*  光击阵
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_TARGET_X = 10
        private constant integer HY_KEY_TARGET_Y = 11
    endglobals

    private function LightStrikeArrayOnDelayExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local unit first
        local group g = AllocationGroup(211)
        local real stunDuration = 1.6
        local real damage = 40 + 40 * level

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, tx, ty, 225, Condition(function FilterLivingEnemyNotMagicImmune))
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call UnitDamageTargetEx(caster, first, 1, damage)
            if UnitAlive(first) then
                call CommonUnitAddStun(first, stunDuration, false)
            endif
            call GroupRemoveUnit(g, first)
        endloop
        call DeallocateGroup(g)
        call KillTreeByCircle(tx, ty, 225)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set caster = null
        set g = null
        set t = null
    endfunction

    function LightStrikeArrayOnSpellEffect takes nothing returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()

        call TimerStart(t, 0.5, false, function LightStrikeArrayOnDelayExpire)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveReal(HY, h, HY_KEY_TARGET_X, GetSpellTargetX())
        call SaveReal(HY, h, HY_KEY_TARGET_Y, GetSpellTargetY())

        set caster = null
        set t = null
    endfunction

endscope
