scope NaturesAttendants

    //***************************************************************************
    //*
    //*  自然之助
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 2
    endglobals

    private function NaturesAttendantsHealFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitAlly(TempUnit, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and GetWidgetLife(candidate) != GetUnitState(candidate, UNIT_STATE_MAX_LIFE)
        set candidate = null
        return ok
    endfunction

    private function NaturesAttendantsWispOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group g = AllocationGroup(195)
        local unit healTarget

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 275, Condition(function NaturesAttendantsHealFilter))
        set healTarget = GroupPickRandomUnit(g)
        call DeallocateGroup(g)
        if healTarget != null then
            call SetWidgetLife(healTarget, GetWidgetLife(healTarget) + 10)
        endif
        if GetTriggerEvalCount(t) >= 10 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set g = null
        set healTarget = null
        return false
    endfunction

    private function ResetAlternateAnimOnDelay takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call AddUnitAnimationProperties(caster, "alternate", false)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set caster = null
        return false
    endfunction

    function NaturesAttendantsOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer i = 1
        local integer wispCount = 2 + 2 * GetUnitAbilityLevel(caster, 'A01B')
        local trigger t = null
        local integer h

        loop
            exitwhen i > wispCount
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call TriggerRegisterTimerEvent(t, 1, true)
            call TriggerAddCondition(t, Condition(function NaturesAttendantsWispOnTick))
            set i = i + 1
        endloop

        if GetUnitTypeId(caster) == 'E02X' then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 0, false)
            call TriggerAddCondition(t, Condition(function ResetAlternateAnimOnDelay))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        endif

        set t = null
        set caster = null
    endfunction

endscope
