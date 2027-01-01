scope Frostbite

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_TICK_COUNT = 0
        private constant integer HY_KEY_LEVEL = 1
    endglobals

    private function OnTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetUnitAbilityLevel(target, 'B017') > 0 and (target != Roshan or LoadInteger(HY, h, HY_KEY_TICK_COUNT) < 2 + LoadInteger(HY, h, HY_KEY_LEVEL)) then
            call UnitDamageTargetEx(caster, target, 1, 37.5)
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, LoadInteger(HY, h, HY_KEY_TICK_COUNT) + 1)
        else
            call UnitRemoveAbility(target, 'B017')
            call FlushChildHashtable(HY, h)
            call PauseTimer(tm)
            call DestroyTimer(tm)
        endif
        set caster = null
        set target = null
        set tm = null
    endfunction

    private function Apply takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local timer tm = CreateTimer()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        call TimerStart(tm, .5, true, function OnTick)
        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_CASTER, caster)
        call SaveInteger(HY, GetHandleId(tm), HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_TARGET, GetSpellTargetUnit())
        call UnitDamageTargetEx(caster, GetSpellTargetUnit(), 1, 37.5)
        set tm = null
        set caster = null
    endfunction

    function FrostbiteOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call Apply()
        endif
    endfunction

endscope
