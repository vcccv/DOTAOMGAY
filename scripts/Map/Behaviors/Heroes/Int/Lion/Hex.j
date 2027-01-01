scope LionHex

    //***************************************************************************
    //*
    //*  妖术
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_TARGET = 0
    endglobals

    // 0秒后重置大小
    private function LionHexOnScaleReset takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        call SetUnitCurrentScaleEx(target, GetUnitCurrentScale(target))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set target = null
        set t = null
        return false
    endfunction

    function LionHexOnSpellEffect takes nothing returns nothing
        local integer h = CreateTimerEventTrigger(0., false, function LionHexOnScaleReset)
        local integer abilityId = GetSpellAbilityId()
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real duration = YDWEGetUnitAbilityDataReal(caster, abilityId, GetUnitAbilityLevel(caster, abilityId), ABILITY_DATA_HERODUR)

        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        set h = CreateTimerEventTrigger(duration + 0.01, false, function LionHexOnScaleReset)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)

        set caster = null
        set target = null
    endfunction

endscope
