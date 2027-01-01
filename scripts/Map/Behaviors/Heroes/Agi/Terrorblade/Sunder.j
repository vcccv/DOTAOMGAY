scope Sunder

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function OnDelayedSwap takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real casterPercent = GetUnitLifePercent(caster)
        local real targetPercent = GetUnitLifePercent(target)
        local real minRatio = 0.25
        call SetWidgetLife(caster, RMaxBJ(GetUnitState(caster, UNIT_STATE_MAX_LIFE) * targetPercent * 0.01, GetUnitState(caster, UNIT_STATE_MAX_LIFE) * minRatio))
        call SetUnitLifePercentBJ(target, casterPercent)
        if GetUnitLifePercent(target) < 25. and GetWidgetLife(target) > 1 then
            call SetUnitLifePercentBJ(target, 25.)
        endif
        call FlushChildHashtable(HY, h)
        set caster = null
        set target = null
        set tm = null
    endfunction

    private function ScheduleSwap takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local unit caster = GetTriggerUnit()
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A07Q'))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TimerStart(tm, 0., false, function OnDelayedSwap)
        set tm = null
        set caster = null
    endfunction

    function SunderOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) or IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(GetSpellTargetUnit())) then
            call ScheduleSwap()
        endif
    endfunction

endscope
