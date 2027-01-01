scope VoodooRestoration

    globals
        private constant integer HY_KEY_CASTER = 14
        // 4265：由死亡守卫召唤时设置，阻止施法期间自动关闭巫毒回复术
        private constant integer HY_KEY_LOCK_TOGGLE = 4265

        private integer enumLevel
    endglobals

    private function OnResetAbility takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = GetUnitAbilityLevel(caster, 'A0NE')
        call UnitRemoveAbility(caster, 'A0NE')
        call UnitAddPermanentAbility(caster, 'A0NE')
        call SetUnitAbilityLevel(caster, 'A0NE', level)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    private function HealAlly takes unit ally, integer level returns nothing
        local real healAmount = (8 + level * 8) / 3
        call SetWidgetLife(ally, GetWidgetLife(ally) + healAmount)
    endfunction

    private function OnEnumHeal takes nothing returns boolean
        if IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) == false and IsAliveNotStrucNotWard(GetFilterUnit()) and IsNotAncientOrBear(GetFilterUnit()) then
            call HealAlly(GetFilterUnit(), enumLevel)
        endif
        return false
    endfunction

    private function HealNearbyAllies takes unit caster returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A0NE')
        local group g = AllocationGroup(420)
        set TempUnit = caster
        set enumLevel = level
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 500, Condition(function OnEnumHeal))
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function DrainMana takes unit caster returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A0NE')
        local real manaPerSec = 4 + 4 * level
        call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) - (manaPerSec / 3))
        if GetUnitState(caster, UNIT_STATE_MANA) < manaPerSec then
            if (LoadInteger(HY, GetHandleId(caster), HY_KEY_LOCK_TOGGLE) == 1) == false then
                call IssueImmediateOrderById(caster, 852178)
            endif
        endif
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER then
            if GetIssuedOrderId() == 852178 then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                set trig = CreateTrigger()
                set h = GetHandleId(trig)
                call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
                call TriggerRegisterTimerEvent(trig, 0, false)
                call TriggerAddCondition(trig, Condition(function OnResetAbility))
            endif
        else
            call HealNearbyAllies(caster)
            call DrainMana(caster)
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function VoodooRestorationOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(trig, .33, true)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_ORDER)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        set caster = null
        set trig = null
    endfunction

endscope
