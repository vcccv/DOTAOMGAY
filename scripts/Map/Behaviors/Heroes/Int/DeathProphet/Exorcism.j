scope Exorcism

    //***************************************************************************
    //*
    //*  驱使恶灵
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_CASTER = 1
        private constant integer HY_KEY_LAST_LIFE = 0
        private constant integer HY_KEY_TICK_COUNT = 0
        private constant integer HY_KEY_CASTER_DEAD = 0
        private constant integer HY_KEY_ACTIVE_DUMMY = 'EXOR'
    endglobals

    private function ExorcismOnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local real lastLife = LoadReal(HY, h, HY_KEY_LAST_LIFE)
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT) + 1

        if IsUnitDeath(caster) and LoadBoolean(HY, h, HY_KEY_CASTER_DEAD) == false then
            call SaveBoolean(HY, h, HY_KEY_CASTER_DEAD, true)
        endif
        if LoadBoolean(HY, h, HY_KEY_CASTER_DEAD) == false then
            call SetUnitPosition(dummy, GetUnitX(caster), GetUnitY(caster))
            if GetWidgetLife(dummy) > lastLife then
                call SetWidgetLife(caster, GetWidgetLife(caster) + (GetWidgetLife(dummy) - lastLife))
                call SaveReal(HY, h, HY_KEY_LAST_LIFE, GetWidgetLife(dummy))
            endif
        endif

        if tickCount > 50 * 50 or IsUnitDeath(caster) or IsUnitDeath(dummy) then
            call PauseTimer(t)
            call DestroyTimer(t)
            call FlushChildHashtable(HY, h)
            call KillUnit(dummy)
        else
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
        endif

        set dummy = null
        set caster = null
        set t = null
    endfunction

    function ExorcismOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e01V', GetUnitX(caster), GetUnitY(caster), 0)
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)

        call KillUnit(LoadUnitHandle(HY, GetHandleId(caster), HY_KEY_ACTIVE_DUMMY))
        call UnitAddPermanentAbility(dummy, 'A44C')
        call SetUnitAbilityLevel(dummy, 'A44C', GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call IssueImmediateOrderById(dummy, 852556)
        call SetWidgetLife(dummy, 1)
        call TimerStart(t, 0.02, true, function ExorcismOnTick)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_LAST_LIFE, 1)
        call SaveUnitHandle(HY, GetHandleId(caster), HY_KEY_ACTIVE_DUMMY, dummy)

        set t = null
        set caster = null
        set dummy = null
    endfunction

endscope
