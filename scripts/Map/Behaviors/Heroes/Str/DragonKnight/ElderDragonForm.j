scope ElderDragonForm

    //***************************************************************************
    //*
    //*  古龙形态
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ELDER_DRAGON_FORM = GetHeroSKillIndexBySlot(HERO_INDEX_DRAGON_KNIGHT, 4)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function OnSyncDragonTail takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call DragonTailSyncLevel(owner)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig = null
        set owner = null
        return false
    endfunction

    function ElderDragonFormOnSyncTailLevel takes nothing returns nothing
        if GetUnitAbilityLevel(TempUnit, 'A0AR') > 0 or GetUnitAbilityLevel(TempUnit, 'QB0G') > 0 then
            call DragonTailSyncLevel(TempUnit)
        endif
    endfunction

    function ElderDragonFormOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerRegisterTimerEvent(trig, .01, false)
        call TriggerAddCondition(trig, Condition(function OnSyncDragonTail))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)

        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnSyncDragonTail))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)

        set caster = null
        set trig = null
    endfunction

    private function OnCorrosiveTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real endTime = LoadReal(HY, GetHandleId(target), 'A0O4')

        call UnitDamageTargetEx(attacker, target, 1, 20)
        if GetGameTime() >= endTime or IsUnitDeath(target) then
            call RemoveSavedReal(HY, GetHandleId(target), 805)
            call UnitRemoveAbility(target, 'A0O4')
            call UnitRemoveAbility(target, 'B0O4')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set attacker = null
        set target = null
        return false
    endfunction

    private function ApplyCorrosiveBreath takes unit attacker, unit target returns nothing
        local trigger trig
        local integer h
        local real endTime = LoadReal(HY, GetHandleId(target), 'A0O4')

        if (endTime > GetGameTime()) == false then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 1, true)
            call TriggerAddCondition(trig, Condition(function OnCorrosiveTick))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            set trig = null
        endif

        call UnitAddPermanentAbility(target, 'A0O4')
        call SaveReal(HY, GetHandleId(target), 'A0O4', (GetGameTime() + 5) * 1.)
    endfunction

    function ElderDragonFormOnAttackHit takes nothing returns nothing
        local integer typeId = GetUnitTypeId(DESource)

        if typeId == 'H00E' or typeId == 'H00F' or typeId == 'H00G' then
            call ApplyCorrosiveBreath(DESource, DETarget)
        endif
    endfunction

    function ElderDragonFormOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ElderDragonFormOnAttackHit", 1)
    endfunction

endscope
