
scope ColdSnap

    globals
        constant integer SKILL_INDEX_COLD_SNAP = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_QUAS, 1)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_FX = 32
    endglobals

    private function ApplyFreezeProc takes unit caster, unit target, integer level returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddPermanentAbility(dummy, 'A0VI')
        call IssueTargetOrderById(dummy, 852095, target)
        if IsUnitMagicImmune(target) == false then
            call UnitDamageTargetEx(caster, target, 1, 25 + 5 * level)
        endif
        set dummy = null
    endfunction

    private function OnSnapMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            // 4263: 触发器内置冷却标记（0.6 秒）
            if GetEventDamage() > 10 and LoadInteger(HY, h, 4263) != 1 and GetOwningPlayer(GetEventDamageSource()) != GetOwningPlayer(GetTriggerUnit()) and FK then
                call DisableTrigger(trig)
                call ApplyFreezeProc(caster, target, level)
                call EnableTrigger(trig)
                call StartTimedTriggerFlag(trig, 4263, .6)
            endif
        else
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set target = null
        set caster = null
        return false
    endfunction

    // 急速冷却
    function ColdSnapOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'Z604')
        call TriggerRegisterTimerEvent(trig, 2.5 + level * .5, false)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnSnapMonitor))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Abilities\\Weapons\\SpiritOfVengeanceMissile\\SpiritOfVengeanceMissile.mdl", target, "overhead"))
        call ApplyFreezeProc(caster, target, level)
        set trig = null
        set caster = null
        set target = null
    endfunction

endscope
