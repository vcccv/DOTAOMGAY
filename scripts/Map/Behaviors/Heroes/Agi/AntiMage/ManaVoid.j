scope ManaVoid

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
    endglobals

    private function ExecuteManaVoid takes unit caster, unit target returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A0E3')
        local real damage = (.35 + .25 * level) * (GetUnitState(target, UNIT_STATE_MAX_MANA) - GetUnitState(target, UNIT_STATE_MANA))
        local group enumGroup = AllocationGroup(128)
        local unit first
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\DragonHawkMissile\\DragonHawkMissile.mdl", target, "chest"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\SpiritOfVengeanceMissile\\SpiritOfVengeanceMissile.mdl", target, "chest"))
        call DestroyEffect(AddSpecialEffect("war3mapImported\\Enchantment.mdx", GetUnitX(target), GetUnitY(target)))
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(target), GetUnitY(target), 500, Condition(function FilterLivingEnemyNonStructureNonWard))
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call UnitDamageTargetEx(caster, first, 1, damage)
            call GroupRemoveUnit(enumGroup, first)
        endloop
        call PlaySoundOnUnitBJ(snd_ManaVoid, 100, target)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

    private function OnDelayedTrigger takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if UnitHasSpellShield(target) == false then
            call ExecuteManaVoid(LoadUnitHandle(HY, h, HY_KEY_CASTER), target)
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
        set target = null
    endfunction

    function ManaVoidOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
        call TimerStart(tm, 0, false, function OnDelayedTrigger)
        set tm = null
    endfunction

endscope
