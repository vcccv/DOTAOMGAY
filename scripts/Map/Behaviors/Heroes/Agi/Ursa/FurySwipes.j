scope FurySwipes

    //***************************************************************************
    //*
    //*  怒意狂击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_FURY_SWIPES = GetHeroSKillIndexBySlot(HERO_INDEX_URSA, 3)

        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_EXPIRE_TIME = 0
        private constant integer HY_KEY_PENDING_HIT = 2
        private constant integer HY_KEY_FX = 10
        private constant integer HY_KEY_BONUS_DAMAGE = 100
    endglobals

    private function ApplyLifesteal takes unit attacker, real damage returns nothing
        local real heal = B4R(attacker) * damage

        if GetUnitAbilityLevel(attacker, 'B075') > 0 then
            if IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) then
                set heal = heal + damage * .15
            else
                set heal = heal + damage * .10
            endif
        endif

        if GetUnitAbilityLevel(attacker, 'BVA1') > 0 then
            set heal = heal + damage * .15
        elseif GetUnitAbilityLevel(attacker, 'BVA2') > 0 then
            set heal = heal + damage * .2
        elseif GetUnitAbilityLevel(attacker, 'BVA3') > 0 then
            set heal = heal + damage * .25
        elseif GetUnitAbilityLevel(attacker, 'BVA4') > 0 then
            set heal = heal + damage * .3
        endif

        if UnitAlive(attacker) then
            call SetWidgetLife(attacker, GetWidgetLife(attacker) + heal)
        endif
    endfunction

    private function OnTickOrDeath takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer stackKey

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            set stackKey = 'FRSW' + GetPlayerId(GetOwningPlayer(attacker))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call UnitRemoveAbility(target, 'A349')
            call UnitRemoveAbility(target, 'B02N')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call RemoveSavedHandle(HY, GetHandleId(target), stackKey)
            call RemoveSavedBoolean(HY, GetHandleId(target), stackKey)
        else
            if LoadBoolean(HY, h, HY_KEY_PENDING_HIT) then
                call UnitDamageTargetEx(attacker, target, 2, LoadReal(HY, h, HY_KEY_BONUS_DAMAGE))
                if IsUnitIllusion(target) == false then
                    call ApplyLifesteal(attacker, LoadReal(HY, h, HY_KEY_BONUS_DAMAGE))
                endif
                call SaveBoolean(HY, h, HY_KEY_PENDING_HIT, false)
            elseif GetGameTime() > LoadReal(HY, h, HY_KEY_EXPIRE_TIME) then
                set stackKey = 'FRSW' + GetPlayerId(GetOwningPlayer(attacker))
                call UnitRemoveAbility(target, 'A349')
                call UnitRemoveAbility(target, 'B02N')
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call RemoveSavedHandle(HY, GetHandleId(target), stackKey)
                call RemoveSavedBoolean(HY, GetHandleId(target), stackKey)
            endif
        endif

        set trig = null
        set attacker = null
        set target = null
        return false
    endfunction

    private function ApplyStack takes unit attacker, unit target returns nothing
        local trigger trig
        local integer h
        local integer targetH = GetHandleId(target)
        local integer pid = GetPlayerId(GetOwningPlayer(attacker))
        local integer stackKey = 'FRSW' + pid
        local integer level = GetUnitAbilityLevel(attacker, 'P067')

        if GetUnitTypeId(target) != 'n00L' then
            if LoadBoolean(HY, targetH, stackKey) == false then
                set trig = CreateTrigger()
                set h = GetHandleId(trig)
                call TriggerRegisterDeathEvent(trig, target)
                call TriggerRegisterTimerEvent(trig, 1, true)
                call TriggerAddCondition(trig, Condition(function OnTickOrDeath))
                call SaveBoolean(HY, targetH, stackKey, true)
                call SaveTriggerHandle(HY, targetH, stackKey, trig)
                call SaveBoolean(HY, h, HY_KEY_PENDING_HIT, true)
                call TriggerRegisterTimerEvent(trig, 0, false)
                call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
                call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\BattleRoar\\RoarTarget.mdl", target, "overhead"))
                call UnitAddPermanentAbility(target, 'A349')
            else
                set trig = LoadTriggerHandle(HY, targetH, stackKey)
                set h = GetHandleId(trig)
                call SaveBoolean(HY, h, HY_KEY_PENDING_HIT, true)
                call TriggerRegisterTimerEvent(trig, 0, false)
            endif

            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            if IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) == false then
                call SaveReal(HY, h, HY_KEY_BONUS_DAMAGE, LoadReal(HY, h, HY_KEY_BONUS_DAMAGE) + 8 + 2 * level)
                call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, GetGameTime() + 6)
            else
                call SaveReal(HY, h, HY_KEY_BONUS_DAMAGE, LoadReal(HY, h, HY_KEY_BONUS_DAMAGE) + 5 + 5 * level)
                call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, GetGameTime() + 12)
            endif
            set trig = null
        endif
    endfunction

    function FurySwipesOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'P067') > 0 and not IsUnitBroken(DESource) then
            call ApplyStack(DESource, DETarget)
        endif
    endfunction

    function FurySwipesOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("FurySwipesOnAttackHit", 3)
    endfunction

endscope
