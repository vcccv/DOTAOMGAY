scope DemonicPurge

    //***************************************************************************
    //*
    //*  邪恶净化
    //*
    //***************************************************************************
    globals
        private constant integer ABILITY_DEMONIC_PURGE = 'A343'
        private constant integer ABILITY_DEMONIC_PURGE_SCEPTER = 'A34J'

        // 共享 HY 键：-charges 面板读取 HY[heroHandle]['A34J'] 与 HY[rechargeTriggerHandle][0]
        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_RECHARGE_REMAINING = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function DemonicPurgeOnDurationTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        if LoadInteger(HY, GetHandleId(target), SHADOW_DEMON_HY_KEY_DISRUPTED_STATE) == 1 then
            call SetUnitInvulnerable(target, false)
        endif
        call UnitDamageTargetEx(caster, target, 1, 4 * (25 + 25 * LoadInteger(HY, h, HY_KEY_LEVEL)))
        if LoadInteger(HY, GetHandleId(target), SHADOW_DEMON_HY_KEY_DISRUPTED_STATE) == 1 then
            call SetUnitInvulnerable(target, true)
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyDemonicPurgeToTarget takes unit caster, unit target returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)

        call TriggerRegisterTimerEvent(t, 5., false)
        call TriggerAddCondition(t, Condition(function DemonicPurgeOnDurationTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call UnitAddAbility(dummy, 'A1SA')
        call SetUnitAbilityLevel(dummy, 'A1SA', GetUnitAbilityLevel(caster, ABILITY_DEMONIC_PURGE) + GetUnitAbilityLevel(caster, ABILITY_DEMONIC_PURGE_SCEPTER))
        call IssueTargetOrderById(dummy, 852111, target)
        if GetUnitAbilityLevel(caster, ABILITY_DEMONIC_PURGE_SCEPTER) > 0 then
            call CIO(target, 5.)
        endif

        set t = null
        set dummy = null
    endfunction

    function DemonicPurgeOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(439)
        local unit caster = GetTriggerUnit()
        local unit candidate

        call GroupEnumUnitsInArea(g, GetSpellTargetX(), GetSpellTargetY(), 225, null)
        loop
            set candidate = FirstOfGroup(g)
            exitwhen candidate == null
            call GroupRemoveUnit(g, candidate)
            if IsUnitEnemy(caster, GetOwningPlayer(candidate)) and not IsUnitDummy(candidate) and IsAliveNotStrucNotWard(candidate) then
                call ApplyDemonicPurgeToTarget(caster, candidate)
            endif
        endloop
        call DeallocateGroup(g)
        set caster = null
        set g = null
    endfunction

    private function DemonicPurgeChargeOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real remaining = LoadReal(HY, h, HY_KEY_RECHARGE_REMAINING)
        local integer charges = LoadInteger(HY, GetHandleId(owner), ABILITY_DEMONIC_PURGE_SCEPTER)

        if charges < 3 then
            set remaining = remaining - 0.2
            if remaining <= 0.00 then
                call SaveInteger(HY, GetHandleId(owner), ABILITY_DEMONIC_PURGE_SCEPTER, charges + 1)
                call SaveReal(HY, h, HY_KEY_RECHARGE_REMAINING, 40.)
            else
                call SaveReal(HY, h, HY_KEY_RECHARGE_REMAINING, remaining * 1.)
            endif
        endif

        set owner = null
        set t = null
        return false
    endfunction

    private function InitDemonicPurgeCharges takes unit owner returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, 0.2, true)
        call TriggerAddCondition(t, Condition(function DemonicPurgeChargeOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveReal(HY, h, HY_KEY_RECHARGE_REMAINING, 40.)
        call SaveInteger(HY, GetHandleId(owner), ABILITY_DEMONIC_PURGE_SCEPTER, 3)
        call SaveTriggerHandle(HY, GetHandleId(owner), ABILITY_DEMONIC_PURGE_SCEPTER, t)
        call DisplayTimedTextToPlayer(GetOwningPlayer(owner), 0, 0, 10, "|c00FF0000提示|r: 你可以输入指令|c00bd2222-charges|r来开启或关闭充能计数面板")

        set t = null
    endfunction

    // 0充能邪恶净化拦截
    function DemonicPurgeUpgradedOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()

        if HaveSavedHandle(HY, GetHandleId(caster), ABILITY_DEMONIC_PURGE_SCEPTER) == false then
            call InitDemonicPurgeCharges(caster)
        endif
        if LoadInteger(HY, GetHandleId(caster), ABILITY_DEMONIC_PURGE_SCEPTER) < 1 then
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "邪恶净化能量点数不足.")
            call EXStopUnit(caster)
        endif

        set caster = null
    endfunction

    function DemonicPurgeUpgradedOnSpellEffect takes nothing returns nothing
        local integer casterHandle = GetHandleId(GetTriggerUnit())

        call DemonicPurgeOnSpellEffect()
        call SaveInteger(HY, casterHandle, ABILITY_DEMONIC_PURGE_SCEPTER, LoadInteger(HY, casterHandle, ABILITY_DEMONIC_PURGE_SCEPTER) - 1)
    endfunction

    function DemonicPurgeUpgradedOnLearn takes nothing returns nothing
        local integer h = GetHandleId(GetTriggerUnit())

        if HaveSavedHandle(HY, h, ABILITY_DEMONIC_PURGE_SCEPTER) == false then
            call InitDemonicPurgeCharges(GetTriggerUnit())
        endif
    endfunction

    function DemonicPurgeOnScepterUpgrade takes nothing returns nothing
        local integer h = GetHandleId(TempUnit)

        if HaveSavedHandle(HY, h, ABILITY_DEMONIC_PURGE_SCEPTER) == false then
            call InitDemonicPurgeCharges(TempUnit)
        endif
    endfunction

endscope
