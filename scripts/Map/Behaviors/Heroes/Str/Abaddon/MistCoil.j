scope MistCoil

    globals
        private constant integer HY_KEY_DELAY_CASTER = 0
        private constant integer HY_KEY_DELAY_TARGET = 1
        private constant integer HY_KEY_SELF_CASTER = 14
        private constant integer HY_KEY_SELF_DAMAGE = 20
    endglobals

    private function OnSelfDamageExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_SELF_CASTER), LoadUnitHandle(HY, h, HY_KEY_SELF_CASTER), 3, LoadReal(HY, h, HY_KEY_SELF_DAMAGE))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set t = null
    endfunction

    private function ApplyCoil takes unit caster, unit target returns nothing
        local real baseValue = 25 + 25 * GetUnitAbilityLevel(caster, 'A0I3')
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        if IsUnitType(caster, UNIT_TYPE_HERO) == false and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if IsUnitAlly(target, GetOwningPlayer(caster)) then
            if UnitAlive(target) then
                call SetWidgetLife(target, GetWidgetLife(target) + 2 * baseValue + 75)
            endif
        else
            call UnitDamageTargetEx(caster, target, 1, 2 * baseValue + 75)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_SELF_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_SELF_DAMAGE, baseValue + 25.)
        call TimerStart(t, 0, false, function OnSelfDamageExpire)
        set t = null
    endfunction

    private function OnDelayExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        call ApplyCoil(LoadUnitHandle(HY, h, HY_KEY_DELAY_CASTER), LoadUnitHandle(HY, h, HY_KEY_DELAY_TARGET))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set t = null
    endfunction

    function MistCoilOnSpellEffect takes nothing returns nothing
        local timer t
        local integer h
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call TimerStart(t, 0, false, function OnDelayExpire)
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_DELAY_TARGET, GetSpellTargetUnit())
            set t = null
        endif
    endfunction

endscope
