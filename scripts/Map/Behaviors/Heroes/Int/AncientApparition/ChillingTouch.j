scope ChillingTouch

    //***************************************************************************
    //*
    //*  极寒之触
    //*
    //***************************************************************************
    globals
        private constant integer ABILITY_CHILLING_TOUCH_BUFF = 'A1HN'

        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_CHARGES = 0
        private constant integer HY_KEY_EXPIRE_TIME = 0
        private constant integer HY_KEY_BONUS_DAMAGE = 1
    endglobals

    function ChillingTouchOnAttack takes nothing returns nothing
        local trigger t
        local integer h

        if GetUnitAbilityLevel(DESource, ABILITY_CHILLING_TOUCH_BUFF) == 1 then
            set t = LoadTriggerHandle(HY, GetHandleId(DESource), ABILITY_CHILLING_TOUCH_BUFF)
            set h = GetHandleId(t)
            call CommonTextTag("+" + I2S(R2I(LoadReal(HY, h, HY_KEY_BONUS_DAMAGE))), 1, DESource, 0.024, 100, 200, 255, 255)
            call UnitDamageTargetEx(DESource, DETarget, 1, LoadReal(HY, h, HY_KEY_BONUS_DAMAGE))
            call SaveInteger(HY, h, HY_KEY_CHARGES, LoadInteger(HY, h, HY_KEY_CHARGES) - 1)
            set t = null
        endif
    endfunction

    function ChillingTouchOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ChillingTouchOnAttack", 3)
    endfunction

    private function ChillingTouchBuffOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitAbilityLevel(target, ABILITY_CHILLING_TOUCH_BUFF) == 0 or GetGameTime() > LoadReal(HY, h, HY_KEY_EXPIRE_TIME) or LoadInteger(HY, h, HY_KEY_CHARGES) <= 0 then
            call RemoveSavedHandle(HY, GetHandleId(target), ABILITY_CHILLING_TOUCH_BUFF)
            call UnitRemoveAbility(target, ABILITY_CHILLING_TOUCH_BUFF)
            call UnitRemoveAbility(target, 'B0CJ')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set target = null
        set t = null
        return false
    endfunction

    private function ApplyChillingTouchEnumUnit takes nothing returns nothing
        local unit ally = GetEnumUnit()
        local integer allyHandle = GetHandleId(ally)
        local trigger t
        local integer h

        if HaveSavedHandle(HY, allyHandle, ABILITY_CHILLING_TOUCH_BUFF) then
            set t = LoadTriggerHandle(HY, allyHandle, ABILITY_CHILLING_TOUCH_BUFF)
            set h = GetHandleId(t)
        else
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call FlushChildHashtable(HY, h)
            call SaveTriggerHandle(HY, allyHandle, ABILITY_CHILLING_TOUCH_BUFF, t)
            call TriggerRegisterTimerEvent(t, 0.2, true)
            call TriggerRegisterDeathEvent(t, ally)
            call TriggerAddCondition(t, Condition(function ChillingTouchBuffOnTick))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, ally)
        endif

        call UnitAddPermanentAbility(ally, ABILITY_CHILLING_TOUCH_BUFF)
        call SaveInteger(HY, h, HY_KEY_CHARGES, Q2 + 2 + LoadInteger(HY, h, HY_KEY_CHARGES))
        call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, GetGameTime() + 30)
        call SaveReal(HY, h, HY_KEY_BONUS_DAMAGE, Q2 * 10 + 40)

        set t = null
        set ally = null
    endfunction

    function ChillingTouchOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(426)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()

        call DestroyEffect(AddSpecialEffect("war3mapImported\\IcyWind.mdl", tx, ty))
        call GroupEnumUnitsInArea(g, tx, ty, 525, Condition(function D3X))
        call GroupAddUnit(g, GetTriggerUnit())
        set Q2 = GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId())
        call ForGroup(g, function ApplyChillingTouchEnumUnit)
        call DeallocateGroup(g)

        set g = null
    endfunction

endscope
