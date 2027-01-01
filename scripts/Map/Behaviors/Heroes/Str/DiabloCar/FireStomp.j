scope FireStomp

    // 火焰重踏 A454
    function FireStompOnSpellEffect takes nothing returns nothing
        local unit u = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(u,'A454')
        local unit u2
        local group g = AllocationGroup(160)
        local real x = GetUnitX(u)
        local real y = GetUnitY(u)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl", x, y))
        call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", x, y))
        set TempUnit = u
        call GroupEnumUnitsInArea(g, x, y, 350, Condition(function FilterLivingEnemyNotMagicImmune))
        loop
            set u2 = FirstOfGroup(g)
        exitwhen u2 == null
            call UnitDamageTargetEx(u, u2, 1, 100 * level)
            call CommonUnitAddStun(u2, level * 1., false)
            call GroupRemoveUnit(g, u2)
        endloop
        call DeallocateGroup(g)
        set u = null
        set u2 = null
    endfunction

    private function RemoveCastEffects takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        call DestroyEffect(LoadEffectHandle(HY, h, 0))
        call DestroyEffect(LoadEffectHandle(HY, h, 1))
        call DestroyEffect(LoadEffectHandle(HY, h, 2))
        call DestroyEffect(LoadEffectHandle(HY, h, 3))
        call DestroyEffect(LoadEffectHandle(HY, h, 4))
        call DestroyEffect(LoadEffectHandle(HY, h, 5))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        set t = null
        return false
    endfunction

    function FireStompOnChannel takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit u = GetTriggerUnit()
        call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterTimerEvent(t, 1.2, false)
        call TriggerAddCondition(t, Condition(function RemoveCastEffects))
        call SaveEffectHandle(HY, h, 0, AddSpecialEffectTarget("Abilities\\Weapons\\RedDragonBreath\\RedDragonMissile.mdl", u, "hand right"))
        call SaveEffectHandle(HY, h, 1, AddSpecialEffectTarget("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeEmbers.mdl", u, "hand right"))
        call SaveEffectHandle(HY, h, 2, AddSpecialEffectTarget("Abilities\\Weapons\\RedDragonBreath\\RedDragonMissile.mdl", u, "weapon left"))
        call SaveEffectHandle(HY, h, 3, AddSpecialEffectTarget("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeEmbers.mdl", u, "weapon left"))
        call SaveEffectHandle(HY, h, 4, AddSpecialEffectTarget("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeEmbers.mdl", u, "right foot"))
        call SaveEffectHandle(HY, h, 5, AddSpecialEffectTarget("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeEmbers.mdl", u, "left foot"))
        set t = null
        set u = null
    endfunction

endscope
