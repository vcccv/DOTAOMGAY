scope FingerOfDeath

    //***************************************************************************
    //*
    //*  死亡一指
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    private function FingerOfDeathSplashOnDelay takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local group g = AllocationGroup(356)
        local unit first
        local real damage = 575. + 150. * LoadInteger(HY, h, HY_KEY_LEVEL)

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 300, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        call GroupRemoveUnit(g, target)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call GroupRemoveUnit(g, first)
            call UnitDamageTargetEx(caster, first, 1, damage)
        endloop
        call DeallocateGroup(g)
        call DestroyTimerAndFlushHT_HY(t)

        set t = null
        set g = null
        set target = null
        set caster = null
    endfunction

    function FingerOfDeathUpgradedOnSpellEffect takes nothing returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()

        call TimerStart(t, 0.25, false, function FingerOfDeathSplashOnDelay)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set caster = null
        set t = null
    endfunction

    function FingerOfDeathOnSpellCast takes nothing returns nothing
        if IsUnitMagicImmune(GetSpellTargetUnit()) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n0LR'))
        endif
    endfunction

endscope
