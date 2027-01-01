scope LandMines

    //***************************************************************************
    //*
    //*  埋布地雷
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_MINE_UNIT = 0
        private constant integer HY_KEY_ARMED_FLAG = 0
        private constant integer HY_KEY_TRIGGERED_FLAG = 0
        private constant integer HY_KEY_WATCHED_MINE = 347
    endglobals

    private function IsEnteredLandMine takes nothing returns boolean
        return IsUnitGoblinLandMine(GetTriggerUnit())
    endfunction

    private function LandMineBlastTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitEnemy(candidate, GetOwningPlayer(TempUnit)) and (not IsUnitWard(candidate) or IsUnitGroundCourier(candidate)) and IsUnitFlying(candidate) == false and RFX(candidate) == false
        set candidate = null
        return ok
    endfunction

    private function LandMineProximityTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitEnemy(candidate, GetOwningPlayer(TempUnit)) and (not IsUnitWard(candidate) or IsUnitGroundCourier(candidate)) and IsUnitFlying(candidate) == false and RFX(candidate) == false and IsUnitAliveBJ(candidate)
        set candidate = null
        return ok
    endfunction

    private function LandMineOnDetonateExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit mine = LoadUnitHandle(HY, h, HY_KEY_MINE_UNIT)
        local group g = AllocationGroup(277)
        local unit first
        local real damage = 0
        local integer unitTypeId = GetUnitTypeId(mine)
        local unit dummy = CreateUnit(GetOwningPlayer(mine), 'e00E', GetUnitX(mine), GetUnitY(mine), 0)

        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set t = null

        call DestroyEffect(AddSpecialEffect("war3mapImported\\NewGroundEX.mdx", GetUnitX(mine), GetUnitY(mine)))
        call KillUnit(mine)

        if unitTypeId == 'n00O' then
            set damage = 350
        elseif unitTypeId == 'n00P' then
            set damage = 450
        elseif unitTypeId == 'n00Q' then
            set damage = 550
        elseif unitTypeId == 'n00N' then
            set damage = 650
        endif

        set TempUnit = mine
        call GroupEnumUnitsInArea(g, GetUnitX(mine), GetUnitY(mine), 500, Condition(function LandMineBlastTargetFilter))
        set WE = WE + 1
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            if IsUnitInRangeXY(first, GetUnitX(mine), GetUnitY(mine), 200) then
                call UnitDamageTargetEx(dummy, first, 5, damage)
            else
                call UnitDamageTargetEx(dummy, first, 5, damage / 2)
            endif
            call GroupRemoveUnit(g, first)
        endloop
        set WE = WE - 1
        call DeallocateGroup(g)

        set g = null
        set first = null
        set mine = null
        set dummy = null
    endfunction

    private function ScheduleLandMineDetonate takes unit mine, real delay returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)

        call SaveUnitHandle(HY, h, HY_KEY_MINE_UNIT, mine)
        call TimerStart(t, delay, false, function LandMineOnDetonateExpire)

        set t = null
    endfunction

    private function LandMineOnWatchEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit mine = LoadUnitHandle(HY, h, HY_KEY_WATCHED_MINE)
        local group g = null

        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            if GetHandleId(GetKillingUnit()) == 0 then
                call ScheduleLandMineDetonate(mine, 0.3)
            else
                call SetUnitAnimationByIndex(GetTriggerUnit(), 4)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            if LoadBoolean(HY, h, HY_KEY_TRIGGERED_FLAG) == false then
                if LoadInteger(HY, h, HY_KEY_ARMED_FLAG) == 0 then
                    call SaveInteger(HY, h, HY_KEY_ARMED_FLAG, 1)
                    call TriggerRegisterUnitInRange(t, mine, 225, null)
                else
                    set g = AllocationGroup(278)
                    set TempUnit = mine
                    call GroupEnumUnitsInArea(g, GetUnitX(mine), GetUnitY(mine), 225, Condition(function LandMineProximityTargetFilter))
                    if FirstOfGroup(g) != null then
                        call TriggerRegisterTimerEvent(t, 0.3, false)
                        call SaveBoolean(HY, h, HY_KEY_TRIGGERED_FLAG, true)
                    endif
                    call DeallocateGroup(g)
                endif
            else
                call ScheduleLandMineDetonate(mine, 0.3)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        else
            if IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(mine)) and (not IsUnitWard(GetTriggerUnit()) or IsUnitGroundCourier(GetTriggerUnit())) and IsUnitFlying(GetTriggerUnit()) == false and RFX(GetTriggerUnit()) == false then
                call TriggerRegisterTimerEvent(t, 0.3, false)
                call SaveBoolean(HY, h, HY_KEY_TRIGGERED_FLAG, true)
            endif
        endif

        set t = null
        set mine = null
        set g = null
        return false
    endfunction

    private function LandMineOnEnterWorld takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterTimerEvent(t, 1.0, true)
        call TriggerRegisterUnitEvent(t, GetTriggerUnit(), EVENT_UNIT_DEATH)
        call TriggerAddCondition(t, Condition(function LandMineOnWatchEvent))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_WATCHED_MINE, GetTriggerUnit())

        set t = null
    endfunction

    function LandMinesOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()

        call YDWETriggerRegisterEnterRectSimpleNull(t, GetWorldBounds())
        call TriggerAddCondition(t, Condition(function IsEnteredLandMine))
        call TriggerAddAction(t, function LandMineOnEnterWorld)

        set t = null
    endfunction

endscope
