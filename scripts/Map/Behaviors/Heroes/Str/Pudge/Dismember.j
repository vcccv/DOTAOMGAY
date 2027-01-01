scope Dismember

    //***************************************************************************
    //*
    //*  肢解
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DISMEMBER = GetHeroSKillIndexBySlot(HERO_INDEX_PUDGE, 4)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TICK_COUNT = 34
        private constant integer HY_KEY_ABIL_ID = 35
        private constant integer HY_KEY_IS_UPGRADED = 36
    endglobals

    private function OnChannelTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT)
        local integer abilId = LoadInteger(HY, h, HY_KEY_ABIL_ID)
        local boolean isUpgraded = LoadBoolean(HY, h, HY_KEY_IS_UPGRADED)
        local real damage

        if isUpgraded then
            set damage = (75 + 50 * level) + GetHeroMaxAttributeValue(caster)
        else
            set damage = 50 + 50 * level
        endif

        if GetTriggerEventId() == EVENT_UNIT_DEATH or GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST then
            if GetTriggerEventId() == EVENT_UNIT_DEATH or (GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST and GetSpellAbilityId() == abilId) then
                call FIX(target)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        elseif GetTriggerEvalCount(trig) > 7 then
            call FIX(target)
            call EXStopUnit(caster)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if level > 0 then
                set tickCount = tickCount + 1
                if (tickCount < 4 and IsUnitType(target, UNIT_TYPE_HERO)) or (tickCount < 7 and IsUnitType(target, UNIT_TYPE_HERO) == false) then
                    if isUpgraded then
                        call SetWidgetLife(caster, GetWidgetLife(caster) + damage)
                    endif
                    call UnitDamageTargetEx(caster, target, 1, damage)
                endif
                call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
            endif
            if IsUnitDeath(target) == false and GetUnitAbilityLevel(target, 'Bdet') == 0 then
                call FAX(caster, target)
            endif
        endif

        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartChannel takes integer abilId, boolean isUpgraded returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, abilId)

        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DEATH)
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerAddCondition(trig, Condition(function OnChannelTick))

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)
        call SaveInteger(HY, h, HY_KEY_ABIL_ID, abilId)
        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, isUpgraded)

        call FAX(caster, target)
        call TriggerEvaluate(trig)

        set trig = null
        set caster = null
        set target = null
    endfunction

    function DismemberOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartChannel('A0FL', false)
        endif
    endfunction

    function DismemberUpgradedOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartChannel('A1CX', true)
        endif
    endfunction

endscope
