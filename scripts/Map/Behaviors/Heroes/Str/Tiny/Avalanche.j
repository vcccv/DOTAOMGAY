scope Avalanche

    //***************************************************************************
    //*
    //*  山崩
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_AVALANCHE = GetHeroSKillIndexBySlot(HERO_INDEX_TINY, 1)

        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7
        private constant integer HY_KEY_CASTER = 14

        private unit enumCaster
        private real enumBonusDamage
    endglobals

    private function TossBonusFilter takes nothing returns boolean
        local unit target = GetFilterUnit()

        // 共享投掷滞空标记 4268：投掷中目标受到额外山崩伤害
        if LoadInteger(HY, GetHandleId(target), 4268) == 1 and IsUnitEnemy(target, GetOwningPlayer(enumCaster)) then
            call UnitDamageTargetEx(enumCaster, target, 1, enumBonusDamage)
        endif
        set target = null
        return false
    endfunction

    private function OnWaveTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', tx, ty, 0)
        local integer level = GetUnitAbilityLevel(caster, 'A0LL')
        local group g = AllocationGroup(286)

        call UnitAddPermanentAbility(dummy, 'A10J')
        call SetUnitAbilityLevel(dummy, 'A10J', level)
        set enumCaster = caster
        if level == 1 then
            set enumBonusDamage = 25
        elseif level == 2 then
            set enumBonusDamage = 45
        elseif level == 3 then
            set enumBonusDamage = 65
        elseif level == 4 then
            set enumBonusDamage = 75
        endif

        call GroupEnumUnitsInArea(g, tx, ty, 275, Condition(function TossBonusFilter))
        call DeallocateGroup(g)
        if GetTriggerEvalCount(trig) > 6 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set caster = null
        set dummy = null
        set g = null
        return false
    endfunction

    function AvalancheOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        local integer level = GetUnitAbilityLevel(caster, 'A0LL')

        call UnitAddPermanentAbility(dummy, 'A10M')
        call SetUnitAbilityLevel(dummy, 'A10M', level)
        call IssuePointOrderById(dummy, 852652, tx, ty)

        call TriggerRegisterTimerEvent(trig, .25, true)
        call TriggerAddCondition(trig, Condition(function OnWaveTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call TriggerEvaluate(trig)

        set caster = null
        set trig = null
        set dummy = null
    endfunction

endscope
