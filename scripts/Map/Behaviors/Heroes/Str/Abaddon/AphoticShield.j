scope AphoticShield

    globals
        private unit enumCaster = null
        private integer enumLevel = 0

        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_ABSORB_LEFT = 362
        // 保存在目标句柄上，记录当前护盾激活状态与触发器句柄以便重施时引爆旧护盾
        private constant integer HY_KEY_SHIELD_ACTIVE = 363
        private constant integer HY_KEY_SHIELD_TRIGGER = 364
    endglobals

    private function BurstDamageEnum takes nothing returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(enumCaster), 'e00E', GetUnitX(GetEnumUnit()), GetUnitY(GetEnumUnit()), 0)
        call UnitAddPermanentAbility(dummy, 'A0MJ')
        call SetUnitAbilityLevel(dummy, 'A0MJ', enumLevel)
        call IssueTargetOrderById(dummy, 852587, GetEnumUnit())
        set dummy = null
    endfunction

    private function BurstArea takes unit caster, unit centerUnit, integer level returns nothing
        local group g = AllocationGroup(300)
        set TempUnit = caster
        set enumLevel = level
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, GetUnitX(centerUnit), GetUnitY(centerUnit), 675, Condition(function DGX))
        call ForGroup(g, function BurstDamageEnum)
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function OnShieldEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local real absorbLeft = LoadReal(HY, h, HY_KEY_ABSORB_LEFT)
        local unit caster = null
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if FK and LoadBoolean(ObjectHashTable, GetHandleId(GetTriggerUnit()), 'A0NS') == false then
                if absorbLeft <= GetEventDamage() then
                    set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
                    set level = LoadInteger(HY, h, HY_KEY_LEVEL)
                    call SaveBoolean(HY, GetHandleId(target), HY_KEY_SHIELD_ACTIVE, false)
                    call RemoveSavedHandle(HY, GetHandleId(target), HY_KEY_SHIELD_TRIGGER)
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(t)
                    call UnitRemoveAbility(target, 'C000')
                    call UnitRemoveAbility(target, 'D000')
                    call SetUnitToReduceDamage(GetTriggerUnit(), absorbLeft)
                    call BurstArea(caster, GetTriggerUnit(), level)
                elseif GetEventDamage() > 0 then
                    call SetUnitToReduceDamage(GetTriggerUnit(), GetEventDamage())
                    call SaveReal(HY, h, HY_KEY_ABSORB_LEFT, (absorbLeft - GetEventDamage()) * 1.)
                endif
            endif
        else
            if GetUnitAbilityLevel(target, 'C000') == 0 or ticks + 1 >= 15 * 5 then
                set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
                set level = LoadInteger(HY, h, HY_KEY_LEVEL)
                call SaveBoolean(HY, GetHandleId(target), HY_KEY_SHIELD_ACTIVE, false)
                call RemoveSavedHandle(HY, GetHandleId(target), HY_KEY_SHIELD_TRIGGER)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call BurstArea(caster, target, level)
                call UnitRemoveAbility(target, 'C000')
                call UnitRemoveAbility(target, 'D000')
            else
                call SaveInteger(HY, h, HY_KEY_TICKS, ticks + 1)
            endif
        endif
        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    function AphoticShieldOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0MF')
        local integer hu = GetHandleId(target)
        local real absorbAmount
        if LoadBoolean(HY, hu, HY_KEY_SHIELD_ACTIVE) then
            call UnitRemoveAbility(target, 'C000')
            call TriggerEvaluate(LoadTriggerHandle(HY, hu, HY_KEY_SHIELD_TRIGGER))
        endif
        call GBX(target)
        if level == 1 then
            set absorbAmount = 100
        elseif level == 2 then
            set absorbAmount = 175
        elseif level == 3 then
            set absorbAmount = 250
        else
            set absorbAmount = 325
        endif
        call UnitAddPermanentAbility(target, 'C000')
        call SaveReal(HY, h, HY_KEY_ABSORB_LEFT, absorbAmount * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(t, .2, true)
        call TriggerAddCondition(t, Condition(function OnShieldEvent))
        call SaveTriggerHandle(HY, hu, HY_KEY_SHIELD_TRIGGER, t)
        call SaveBoolean(HY, hu, HY_KEY_SHIELD_ACTIVE, true)
        set t = null
        set target = null
        set caster = null
    endfunction

endscope
