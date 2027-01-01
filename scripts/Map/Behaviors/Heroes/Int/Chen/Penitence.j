scope Penitence

    //***************************************************************************
    //*
    //*  赎罪
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_SLOW_ABILITY = 1
        private constant integer HY_KEY_TIMER = 2
    endglobals

    // 由 DamageSystem 的后伤害事件调用，直接修改本次已经过技能增强的伤害。
    function PenitenceDamagedEvent takes nothing returns nothing
        local real ratio
        if DEDamage > 0. and GetUnitAbilityLevel(DETarget, 'B05H') > 0 then
            set ratio = LoadReal(HY, GetHandleId(DETarget), 'A0KM')
            if ratio > 0. then
                set DEDamage = DEDamage * (1. + ratio)
                call MHDamageEvent_SetDamage(DEDamage)
            endif
        endif
    endfunction

    private function OnExpired takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        call DisableTrigger(t)
        call RemoveSavedHandle(HY, GetHandleId(target), 'A0KM')
        call RemoveSavedReal(HY, GetHandleId(target), 'A0KM')
        call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_SLOW_ABILITY))
        call UnitRemoveAbility(target, 'B05H')
        call DestroyTimer(LoadTimerHandle(HY, h, HY_KEY_TIMER))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        set t = null
        set target = null
        return false
    endfunction

    function PenitenceOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0KM')
        local integer slowAbilityId = 'A3QU' - 1 + level
        local integer targetH = GetHandleId(target)
        local trigger t = LoadTriggerHandle(HY, targetH, 'A0KM')
        local integer h = GetHandleId(t)

        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\HolyBolt\\HolyBoltSpecialArt.mdl", caster, "chest"))
        // 每个受害者只保留一份增伤；重施刷新时间，换级时替换减速。
        if t == null then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveTriggerHandle(HY, targetH, 'A0KM', t)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveTimerHandle(HY, h, HY_KEY_TIMER, CreateTimer())
            call TriggerRegisterTimerExpireEvent(t, LoadTimerHandle(HY, h, HY_KEY_TIMER))
            call TriggerRegisterDeathEvent(t, target)
            call TriggerAddCondition(t, Condition(function OnExpired))
        elseif LoadInteger(HY, h, HY_KEY_SLOW_ABILITY) != slowAbilityId then
            call UnitRemoveAbility(target, LoadInteger(HY, h, HY_KEY_SLOW_ABILITY))
            call UnitRemoveAbility(target, 'B05H')
        endif
        call UnitAddPermanentAbility(target, slowAbilityId)
        call SaveInteger(HY, h, HY_KEY_SLOW_ABILITY, slowAbilityId)
        call SaveReal(HY, targetH, 'A0KM', 0.1 + 0.05 * level)
        call TimerStart(LoadTimerHandle(HY, h, HY_KEY_TIMER), 7., false, null)

        set t = null
        set target = null
        set caster = null
    endfunction

endscope
