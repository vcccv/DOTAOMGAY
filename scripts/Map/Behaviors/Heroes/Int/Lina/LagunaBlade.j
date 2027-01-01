scope LagunaBlade

    //***************************************************************************
    //*
    //*  神灭斩
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_DAMAGE_TYPE = 1
    endglobals

    function LagunaBladeOnSpellCast takes nothing returns nothing
        if IsUnitMagicImmune(GetSpellTargetUnit()) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n0LR'))
        endif
    endfunction

    private function LagunaBladeOnDelayExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real damage = 0
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if level == 1 then
            set damage = 450
        elseif level == 2 then
            set damage = 650
        elseif level == 3 then
            set damage = 850
        endif

        call UnitDamageTargetEx(caster, target, LoadInteger(HY, h, HY_KEY_DAMAGE_TYPE), damage)
        call DestroyTimerAndFlushHT_HY(t)

        set caster = null
        set target = null
        set t = null
    endfunction

    function LagunaBladeOnSpellEffect takes nothing returns nothing
        local timer t
        local integer h
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if not UnitHasSpellShield(target) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call TimerStart(t, 0.25, false, function LagunaBladeOnDelayExpire)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
            if GetSpellAbilityId() == 'A01P' then
                call SaveInteger(HY, h, HY_KEY_DAMAGE_TYPE, 1)
            else
                call SaveInteger(HY, h, HY_KEY_DAMAGE_TYPE, 7)
            endif
        endif

        set caster = null
        set target = null
        set t = null
    endfunction

endscope
