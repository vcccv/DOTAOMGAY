scope SoulCatcher

    //***************************************************************************
    //*
    //*  灵魂猎手
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_AMP_RATIO = 0
        private constant integer HY_KEY_REENTRY_GUARD = 0
        private constant integer HY_KEY_EFFECT = 32
    endglobals

    private function SoulCatcherOnTargetEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if LoadBoolean(HY, h, HY_KEY_REENTRY_GUARD) == false then
                call SaveBoolean(HY, h, HY_KEY_REENTRY_GUARD, true)
                call UnitDamageTargetEx(GetEventDamageSource(), GetTriggerUnit(), 3, GetEventDamage() * LoadReal(HY, h, HY_KEY_AMP_RATIO))
                call SaveBoolean(HY, h, HY_KEY_REENTRY_GUARD, false)
            endif
        else
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        return false
    endfunction

    function SoulCatcherOnSpellEffect takes nothing returns nothing
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local group g = AllocationGroup(438)
        local unit caster = GetTriggerUnit()
        local unit target
        local trigger t
        local integer h
        local real ampRatio

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 450, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        set target = LoadUnitHandle(HY, GetHandleId(caster), SHADOW_DEMON_HY_KEY_DISRUPTED_TARGET)
        if target != null then
            if IsUnitInRangeXY(target, x, y, 450) and IsUnitEnemy(target, GetOwningPlayer(caster)) then
                call GroupAddUnit(g, target)
            endif
        endif
        set target = GroupPickRandomUnit(g)
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffect("war3mapImported\\Desecrate.mdx", x, y))

        if target != null then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
            call TriggerRegisterTimerEvent(t, 12, false)
            set ampRatio = 0.1 + 0.1 * GetUnitAbilityLevel(caster, GetSpellAbilityId())
            call TriggerAddCondition(t, Condition(function SoulCatcherOnTargetEvent))
            call SaveReal(HY, h, HY_KEY_AMP_RATIO, ampRatio)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
            call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\void.mdx", target, "chest"))
        endif

        set g = null
        set caster = null
        set target = null
        set t = null
    endfunction

endscope
