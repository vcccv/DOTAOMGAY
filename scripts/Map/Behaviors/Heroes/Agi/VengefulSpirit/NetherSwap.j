scope NetherSwap

    globals
        private constant integer HY_KEY_UNIT = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_CASTER_X = 64
        private constant integer HY_KEY_CASTER_Y = 65
        private constant integer HY_KEY_TARGET_X = 66
        private constant integer HY_KEY_TARGET_Y = 67
    endglobals

    private function OnRestorePathing takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_UNIT)
        if UnitAlive(target) then
            call SetUnitPathing(target, true)
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set target = null
        set trig = null
        return false
    endfunction

    private function OnSwapTimer takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real x1 = LoadReal(HY, h, HY_KEY_CASTER_X)
        local real x2 = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real y1 = LoadReal(HY, h, HY_KEY_CASTER_Y)
        local real y2 = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local trigger pathTrig
        call SetUnitPosition(caster, x2, y2)
        if (A4X(x1, y1) == false or IsPointInRegion(TerrainCliffRegion, x1, y1)) and IsUnitType(target, UNIT_TYPE_HERO) then
            set pathTrig = CreateTrigger()
            call SaveUnitHandle(HY, GetHandleId(pathTrig), HY_KEY_UNIT, target)
            call TriggerRegisterTimerEvent(pathTrig, 5, false)
            call SetUnitPathing(target, false)
            call TriggerAddCondition(pathTrig, Condition(function OnRestorePathing))
            set pathTrig = null
        endif
        call SetUnitPosition(target, x1, y1)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    function NetherSwapOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        if IsTerrainPathable(GetUnitX(caster), GetUnitY(caster), PATHING_TYPE_WALKABILITY) and not IsUnitDummy(caster) then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n03B'))
        endif
        set caster = null
    endfunction

    function NetherSwapOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real x1 = GetUnitX(caster)
        local real y1 = GetUnitY(caster)
        local real x2 = GetUnitX(target)
        local real y2 = GetUnitY(target)
        local trigger trig
        local integer h
        local boolean isAlly = IsUnitAlly(caster, GetOwningPlayer(target))
        local boolean hasEchoShell = GetUnitAbilityLevel(target, 'A3E9') == 1
        if IsUnitDummy(caster) or (isAlly == false and hasEchoShell) then
            if not IsUnitDummy(caster) then
                call PlayLotusReflectEffect(target)
                call SetUnitPosition(target, x2, y2)
                call SetUnitPosition(caster, x1, y1)
            endif
            set target = null
            set caster = null
            return
        endif
        if isAlly or not UnitHasSpellShield(target) then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveReal(HY, h, HY_KEY_CASTER_X, x1 * 1.)
            call SaveReal(HY, h, HY_KEY_TARGET_X, x2 * 1.)
            call SaveReal(HY, h, HY_KEY_CASTER_Y, y1 * 1.)
            call SaveReal(HY, h, HY_KEY_TARGET_Y, y2 * 1.)
            call TriggerRegisterTimerEvent(trig, 0, false)
            call TriggerAddCondition(trig, Condition(function OnSwapTimer))
            call ALX("SPLK", x1, y1, x2, y2, .5, 0, 1, 1, .3)
            call KillTreeByCircle(x1, y1, 300)
            call KillTreeByCircle(x2, y2, 300)
        endif
        set caster = null
        set target = null
        set trig = null
    endfunction

endscope
