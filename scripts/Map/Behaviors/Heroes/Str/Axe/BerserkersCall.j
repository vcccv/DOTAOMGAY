
scope BerserkersCall

    globals
        constant integer SKILL_INDEX_BERSERKERS_CALL = GetHeroSKillIndexBySlot(HERO_INDEX_AXE, 1)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TICKS = 34
        private constant integer HY_KEY_TAUNT_GROUP = 220
        private constant integer HY_KEY_FX_COUNT = 365
        private constant integer HY_KEY_FX_BASE = 2700

        private unit enumCaster = null
        private integer enumTrigHandle = 0
        private integer enumFxCount = 0
    endglobals

    // 护甲、状态和强制攻击共用同一组 0.2 秒计时。
    private function TauntTicks takes integer level returns integer
        return 8 + 2 * level
    endfunction

    private function IsValidTauntFilter takes nothing returns boolean
        return FilterLivingEnemyNonStructureNonWard() and RFX(GetFilterUnit()) == false
    endfunction

    private function DestroyTargetEffects takes integer h, integer fxCount returns nothing
        local integer i = 1
        loop
        exitwhen i > fxCount
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + i))
            set i = i + 1
        endloop
    endfunction

    private function OnForceAttack takes nothing returns nothing
        call UnitWakeUp(GetEnumUnit())
        call IssueTargetOrderById(GetEnumUnit(), 851983, enumCaster)
    endfunction

    private function OnClearTauntBuff takes nothing returns nothing
        call UnitRemoveAbility(GetEnumUnit(), 'C003')
        call UnitRemoveAbility(GetEnumUnit(), 'D003')
    endfunction

    private function OnTauntMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local group g = LoadGroupHandle(HY, h, HY_KEY_TAUNT_GROUP)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer fxCount = LoadInteger(HY, h, HY_KEY_FX_COUNT)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            set ticks = ticks + 1
            if GetTriggerEventId() == EVENT_WIDGET_DEATH then
                set ticks = 9999
            endif
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if ticks >= TauntTicks(level) then
                call UnitSubStateBonus(caster, 30, UNIT_BONUS_ARMOR)
                call UnitRemoveAbility(caster, 'A0I5')
                call ForGroup(g, function OnClearTauntBuff)
                call DeallocateGroup(g)
                call DestroyTargetEffects(h, fxCount)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            else
                call DisableTrigger(trig)
                set enumCaster = caster
                call ForGroup(g, function OnForceAttack)
                call EnableTrigger(trig)
            endif
        else
            if IsUnitInGroup(GetTriggerUnit(), g) and UnitIsSleeping(GetTriggerUnit()) == false and GetIssuedOrderId() != 851973 and K0V == false then
                call DisableTrigger(trig)
                call IssueTargetOrderById(GetTriggerUnit(), 851983, caster)
                call EnableTrigger(trig)
            endif
        endif
        set trig = null
        set g = null
        set caster = null
        return false
    endfunction

    private function OnApplyTaunt takes nothing returns nothing
        local unit target = GetEnumUnit()
        set enumFxCount = enumFxCount + 1
        call UnitAddAbilityToTimed(target, 'C003', 1, TauntTicks(GetUnitAbilityLevel(enumCaster, 'A0I6')) * .2, 'D003')
        call SaveEffectHandle(HY, enumTrigHandle, HY_KEY_FX_BASE + enumFxCount, AddSpecialEffectTarget("Abilities\\Weapons\\LavaSpawnMissile\\LavaSpawnBirthMissile.mdl", target, "chest"))
        set target = null
    endfunction

    // 狂战士之吼
    function BerserkersCallOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0I6')
        local group g = AllocationGroup(302)
        set TempUnit = caster
        set enumCaster = caster
        set enumFxCount = 0
        set enumTrigHandle = h
        call UnitAddStateBonus(caster, 30, UNIT_BONUS_ARMOR)
        call UnitAddAbilityLevel1ToTimed(caster, 'C004', 'D004', TauntTicks(level) * .2)
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 325, Condition(function IsValidTauntFilter))
        call ForGroup(g, function OnApplyTaunt)
        call ForGroup(g, function OnForceAttack)
        call SaveInteger(HY, h, HY_KEY_FX_COUNT, enumFxCount)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveGroupHandle(HY, h, HY_KEY_TAUNT_GROUP, g)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(trig, Condition(function OnTauntMonitor))
        set trig = null
        set g = null
        set caster = null
    endfunction

endscope
