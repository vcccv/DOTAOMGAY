scope Inferno

    // 地狱 A456
    private function RestoreAttack takes nothing returns nothing
        call UnitAddStateBonus(GetEnumUnit(), LoadInteger(HY, GetHandleId(GetEnumUnit()),'MDMG'), UNIT_BONUS_ATTACK_DAMAGE)
    endfunction

    private function OnInfernoEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit u = LoadUnitHandle(HY, h, 0)
        local integer damageValue
        local integer level = LoadInteger(HY, h, 0)
        local real LTR
        local group g = LoadGroupHandle(HY, h, 100)
        local unit u2
        local group gg
        if LoadBoolean(HY, h, 0) == false and GetTriggerEventId() == EVENT_UNIT_ATTACKED then
            set damageValue = LoadInteger(HY, GetHandleId(GetAttacker()),'MDMG') + 5 + 5 * level
            call UnitSubStateBonus(GetAttacker(), 5 + 5 * level, UNIT_BONUS_ATTACK_DAMAGE)
            call SaveInteger(HY, GetHandleId(GetAttacker()),'MDMG', damageValue)
            call GroupAddUnit(g, GetAttacker())
        elseif LoadBoolean(HY, h, 0) == false and GetGameTime()> LoadReal(HY, h, 0) or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SaveBoolean(HY, h, 0, true)
            call SaveInteger(HY, h,-1, 5 * 4)
            call DestroyEffect(LoadEffectHandle(HY, h, 1))
            call DestroyEffect(LoadEffectHandle(HY, h, 2))
            call DestroyEffect(LoadEffectHandle(HY, h, 3))
            call DestroyEffect(LoadEffectHandle(HY, h, 4))
            call DestroyEffect(LoadEffectHandle(HY, h, 5))
            call DestroyEffect(LoadEffectHandle(HY, h, 6))
            call DestroyEffect(LoadEffectHandle(HY, h, 7))
            call DestroyEffect(LoadEffectHandle(HY, h, 8))
        elseif LoadBoolean(HY, h, 0) then
            call SaveInteger(HY, h,-1, LoadInteger(HY, h,-1)-1)
            if LoadInteger(HY, h,-1)<= 0 then
                call ForGroup(g, function RestoreAttack)
                call DeallocateGroup(g)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        else
            set gg = AllocationGroup(161)
            set TempUnit = u
            call GroupEnumUnitsInArea(gg, GetUnitX(u), GetUnitY(u), 350, Condition(function FilterLivingEnemyNonStructureNonWard))
            set LTR =(level * 25 + 50)/ 5
            loop
                set u2 = FirstOfGroup(gg)
            exitwhen u2 == null
                call UnitDamageTargetEx(u, u2, 1, LTR)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\ImmolationRed\\ImmolationRedDamage.mdl", u2, "chest"))
                call GroupRemoveUnit(gg, u2)
            endloop
            call DeallocateGroup(gg)
        endif
        set g = null
        set u = null
        set t = null
        return false
    endfunction

    function InfernoOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit u = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(u, GetSpellAbilityId())
        local group g = AllocationGroup(162)
        local string ss = "Objects\\Spawnmodels\\Other\\FlameThrower\\FlameThrowerSpawnObj.mdl"
        local string s = "Abilities\\Weapons\\RedDragonBreath\\RedDragonMissile.mdl"
        call TriggerRegisterTimerEvent(t, .2, true)
        call TriggerRegisterDeathEvent(t, u)
        call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_ATTACKED)
        call SaveUnitHandle(HY, h, 0, u)
        call SaveGroupHandle(HY, h, 100, g)
        call SaveInteger(HY, h, 0, level)
        call SaveReal(HY, h, 0, GetGameTime() + 14)
        call SaveEffectHandle(HY, h, 1, AddSpecialEffectTarget("Abilities\\Weapons\\RedDragonBreath\\RedDragonMissile.mdl", u, "origin"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "weapon"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "hand left"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "hand right"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "foot left"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "foot right"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "head"))
        call DestroyEffect(AddSpecialEffectTarget(ss, u, "chest"))
        call SaveEffectHandle(HY, h, 2, AddSpecialEffectTarget(s, u, "weapon"))
        call SaveEffectHandle(HY, h, 3, AddSpecialEffectTarget(s, u, "hand left"))
        call SaveEffectHandle(HY, h, 4, AddSpecialEffectTarget(s, u, "hand right"))
        call SaveEffectHandle(HY, h, 5, AddSpecialEffectTarget(s, u, "foot left"))
        call SaveEffectHandle(HY, h, 6, AddSpecialEffectTarget(s, u, "foot right"))
        call SaveEffectHandle(HY, h, 7, AddSpecialEffectTarget(s, u, "head"))
        call SaveEffectHandle(HY, h, 8, AddSpecialEffectTarget(s, u, "chest"))
        call TriggerAddCondition(t, Condition(function OnInfernoEvent))
        set t = null
        set u = null
    endfunction

endscope
