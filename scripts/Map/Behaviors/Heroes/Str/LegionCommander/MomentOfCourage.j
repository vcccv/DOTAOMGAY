scope MomentOfCourage

    //***************************************************************************
    //*
    //*  勇气之霎
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MOMENT_OF_COURAGE = GetHeroSKillIndexBySlot(HERO_INDEX_LEGION_COMMANDER, 3)

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_BUFF_ABIL_ID = 59
        private constant integer HY_KEY_TIMER_OWNER = 0
    endglobals

    private function OnBuffExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer buffAbilId = LoadInteger(HY, h, HY_KEY_BUFF_ABIL_ID)

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call UnitRemoveAbility(owner, buffAbilId)
        call UnitRemoveAbility(owner, 'B0FJ')
        call UnitRemoveAbility(owner, 'B0FK')

        set trig = null
        set owner = null
        return false
    endfunction

    private function OnCleanupTimer takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_TIMER_OWNER)

        call UnitRemoveAbility(owner, 'A2GD')
        call UnitRemoveAbility(owner, 'A2GE')
        call UnitRemoveAbility(owner, 'A2GF')
        call UnitRemoveAbility(owner, 'A2GC')
        call UnitRemoveAbility(owner, 'B0FJ')
        call UnitRemoveAbility(owner, 'B0FK')
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)

        set tm = null
        set owner = null
    endfunction

    private function ApplyCounterLifesteal takes unit attacker, unit target returns nothing
        local timer tm = CreateTimer()

        call TimerStart(tm, 0, false, function OnCleanupTimer)
        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_TIMER_OWNER, attacker)
        if not IsUnitIllusion(target) and not IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) and not IsUnitType(target, UNIT_TYPE_STRUCTURE) then
            call UnitRegenLife(attacker, attacker, DEDamage * (.1 * GetUnitAbilityLevel(attacker, HeroSkill_BaseId[SKILL_INDEX_MOMENT_OF_COURAGE]) + .45))
        endif
        set tm = null
    endfunction

    private function TriggerCounter takes unit owner returns nothing
        local trigger trig
        local integer h
        local integer baseId = HeroSkill_BaseId[SKILL_INDEX_MOMENT_OF_COURAGE]
        local integer level = GetUnitAbilityLevel(owner, baseId)
        local integer buffAbilId
        local integer probability = 25

        if IsUnitType(DESource, UNIT_TYPE_HERO) then
            set probability = 35
        endif
        if GetUnitPseudoRandom(owner, baseId, probability) then
            call StartUnitAbilityCooldown(owner, baseId)
            if level == 1 then
                set buffAbilId = 'A2GD'
            elseif level == 2 then
                set buffAbilId = 'A2GE'
            elseif level == 3 then
                set buffAbilId = 'A2GF'
            elseif level == 4 then
                set buffAbilId = 'A2GC'
            endif
            call UnitAddPermanentAbility(owner, buffAbilId)
            call UnitHideAbility(owner, buffAbilId)

            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterDeathEvent(trig, owner)
            call TriggerRegisterTimerEvent(trig, .5, false)
            call TriggerAddCondition(trig, Condition(function OnBuffExpired))
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call SaveInteger(HY, h, HY_KEY_BUFF_ABIL_ID, buffAbilId)
            set trig = null
        endif
    endfunction

    private function TryTriggerCounter takes unit attacker, unit owner returns nothing
        local integer baseId = HeroSkill_BaseId[SKILL_INDEX_MOMENT_OF_COURAGE]

        if GetUnitAbilityLevel(owner, baseId) > 0 and GetUnitAbilityCooldownRemaining(owner, baseId) == 0. and IsUnitEnemy(owner, GetOwningPlayer(attacker)) and not IsUnitBroken(owner) then
            call TriggerCounter(owner)
        endif
    endfunction

    function MomentOfCourageOnAttacked takes nothing returns nothing
        call TryTriggerCounter(DESource, DETarget)
    endfunction

    // 吸血部分
    function MomentOfCourageOnAttackHit takes nothing returns nothing
        if LoadInteger(HY, EO, 120) > 0 and (GetUnitAbilityLevel(DESource, 'A2GD') > 0 or GetUnitAbilityLevel(DESource, 'A2GE') > 0 or GetUnitAbilityLevel(DESource, 'A2GF') > 0 or GetUnitAbilityLevel(DESource, 'A2GC') > 0) then
            call SaveInteger(HY, EO, 120, LoadInteger(HY, EO, 120) - 1)
            call ApplyCounterLifesteal(DESource, DETarget)
        endif
    endfunction

    function MomentOfCourageOnAttackStart takes nothing returns nothing
        call SaveBoolean(HY, EO, 120, GetUnitAbilityLevel(DESource, 'B0FJ') > 0)
        if GetUnitAbilityLevel(DESource, 'B0FJ') > 0 then
            call SaveInteger(HY, EO, 120, LoadInteger(HY, EO, 120) + 1)
        endif
    endfunction

    function MomentOfCourageOnInitializer takes nothing returns nothing
        // 受伤
        call RegisterUnitAttackFunc("MomentOfCourageOnAttackHit", 1)
        // 攻击者是英雄
        call RegisterUnitAttackFunc("MomentOfCourageOnAttackStart", -2)
        // 单位被攻击
        call RegisterUnitAttackFunc("MomentOfCourageOnAttacked", -1)
    endfunction

endscope
