scope ReapersScythe

    //***************************************************************************
    //*
    //*  死神镰刀
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DAMAGE_FACTOR = 680
    endglobals

    private function ReapersScytheOnExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real damageFactor = LoadReal(HY, h, HY_KEY_DAMAGE_FACTOR)

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\AnimateDead\\AnimateDeadTarget.mdl", target, "origin"))
        call UnitDamageTargetEx(caster, target, 1, damageFactor * (GetUnitState(target, UNIT_STATE_MAX_LIFE) - GetWidgetLife(target)))

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function CastReapersScythe takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer normalLevel = GetUnitAbilityLevel(caster, 'A067')
        local integer scepterLevel = GetUnitAbilityLevel(caster, 'A08P')
        local real damageFactor = 0

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if normalLevel == 1 then
            set damageFactor = 0.4
        elseif normalLevel == 2 or scepterLevel == 1 then
            set damageFactor = 0.6
        elseif normalLevel == 3 or scepterLevel == 2 then
            set damageFactor = 0.9
        elseif scepterLevel == 3 then
            set damageFactor = 1.2
        endif

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_DAMAGE_FACTOR, damageFactor * 1.)
        call TriggerRegisterTimerEvent(t, 1., false)
        call TriggerAddCondition(t, Condition(function ReapersScytheOnExpire))
        // 共享 HY 键 4333（击杀归属）与 4418（神杖禁止买活）
        call StartTimedUnitFlag(target, 4333, 1.5)
        call SavePlayerHandle(HY, GetHandleId(target), 4333, GetOwningPlayer(caster))
        if scepterLevel > 0 then
            call StartTimedUnitFlag(target, 4418, 1.51)
        endif

        set t = null
        set caster = null
        set target = null
    endfunction

    function ReapersScytheOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call CastReapersScythe()
        endif
    endfunction

endscope
