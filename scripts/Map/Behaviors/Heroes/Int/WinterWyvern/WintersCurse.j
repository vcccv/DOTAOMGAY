scope WintersCurse

    // 注：指令拦截辅助函数 QRA（由 war3map.j 前段 UUA 直接调用）以及击杀归属全局 PG
    // （由 war3map.j 死亡结算读取）均保留在 war3map.j 中。

    globals
        private trigger enumTrigger = null
        private unit enumPrimaryTarget = null
        private group enumAffectedGroup = null

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_GROUP = 22
        private constant integer HY_KEY_TICKS = 34
        private constant integer HY_KEY_AOE_EFFECT = 176
        // 保存在受嘲讽单位句柄上，与 DamageSystem.j 及 war3map.j 击杀归属共用的标记键
        private constant integer HY_KEY_CURSE_TAUNT = 4328
    endglobals

    private function ForceAttackEnum takes nothing returns nothing
        local unit affected = GetEnumUnit()
        call DisableTrigger(enumTrigger)
        call UnitWakeUp(affected)
        call IssueTargetOrderById(affected, 851983, enumPrimaryTarget)
        call EnableTrigger(enumTrigger)
        set affected = null
    endfunction

    private function ReleaseTauntEnum takes nothing returns nothing
        call StartTimedUnitFlag(GetEnumUnit(), HY_KEY_CURSE_TAUNT, .75)
        if IsUnitType(GetEnumUnit(), UNIT_TYPE_HERO) then
            call SelectUnitAddForPlayer(GetEnumUnit(), GetOwningPlayer(GetEnumUnit()))
        endif
    endfunction

    private function AddAffectedEnum takes nothing returns nothing
        local unit affected = GetEnumUnit()
        if IsUnitInGroup(affected, enumAffectedGroup) == false then
            call GroupAddUnit(enumAffectedGroup, affected)
            call TriggerRegisterUnitEvent(enumTrigger, affected, EVENT_UNIT_ISSUED_TARGET_ORDER)
            call TriggerRegisterUnitEvent(enumTrigger, affected, EVENT_UNIT_ISSUED_POINT_ORDER)
            call SaveInteger(HY, GetHandleId(affected), HY_KEY_CURSE_TAUNT, 1)
        endif
        set affected = null
    endfunction

    private function OnTickOrOrder takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        local group affectedGroup = LoadGroupHandle(HY, h, HY_KEY_GROUP)
        local group nearby
        if GetTriggerEventId() != EVENT_UNIT_ISSUED_TARGET_ORDER and GetTriggerEventId() != EVENT_UNIT_ISSUED_POINT_ORDER then
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            set enumAffectedGroup = affectedGroup
            set enumTrigger = t
            set nearby = AllocationGroup(485)
            set TempUnit = caster
            call GroupEnumUnitsInArea(nearby, GetUnitX(target), GetUnitY(target), 350, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
            call GroupRemoveUnit(nearby, target)
            call ForGroup(nearby, function AddAffectedEnum)
            call DeallocateGroup(nearby)
            if ticks == (2.25 + .25 * level) * 20 or IsUnitDeath(target) then
                call ForGroup(affectedGroup, function ReleaseTauntEnum)
                call UnitRemoveAbility(target, 'A342')
                call DeallocateGroup(affectedGroup)
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_AOE_EFFECT))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                set enumTrigger = t
                set enumPrimaryTarget = target
                call ForGroup(affectedGroup, function ForceAttackEnum)
            endif
        else
            if UnitIsSleeping(GetTriggerUnit()) == false and GetUnitAbilityLevel(GetTriggerUnit(), 'B008') == 0 and GetIssuedOrderId() != 851973 then
                call DisableTrigger(t)
                call ClearSelectionForPlayer(GetOwningPlayer(GetTriggerUnit()))
                call IssueTargetOrderById(GetTriggerUnit(), 851983, target)
                call EnableTrigger(t)
            endif
        endif
        set t = null
        set caster = null
        set target = null
        set affectedGroup = null
        set nearby = null
        return false
    endfunction

    private function StartCurse takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A0Z0')
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        set PG = caster
        call UnitAddPermanentAbility(target, 'A342')
        call UnitAddAbility(dummy, 'A2NJ')
        call SetUnitAbilityLevel(dummy, 'A2NJ', level)
        call IssueTargetOrderById(dummy, 852095, target)
        call TriggerRegisterTimerEvent(t, .05, true)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveGroupHandle(HY, h, HY_KEY_GROUP, AllocationGroup(486))
        call SaveEffectHandle(HY, h, HY_KEY_AOE_EFFECT, AddSpecialEffect("war3mapImported\\WintersCurseAoE.mdx", GetUnitX(target), GetUnitY(target)))
        call TriggerAddCondition(t, Condition(function OnTickOrOrder))
        set caster = null
        set target = null
        set dummy = null
        set t = null
    endfunction

    function WintersCurseOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartCurse()
        endif
    endfunction

endscope
