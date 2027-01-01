scope DarkPact

    globals
        private constant integer HY_KEY_SELF_DAMAGE = 0
        private constant integer HY_KEY_DAMAGE = 0
        private constant integer HY_KEY_CASTER = 2
    endglobals

    private function DealNonLethalSelfDamage takes unit caster, real damage returns nothing
        if GetWidgetLife(caster) <= damage * .75 then
            set damage = GetWidgetLife(caster) / .75 - 10
        endif
        call UnitDamageTargetEx(caster, caster, 1, damage)
    endfunction

    private function OnPulse takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local group enumGroup
        local integer count = GetTriggerEvalCount(trig)
        local unit first
        local real damage
        local boolean hasSelfDamage = LoadBoolean(HY, h, HY_KEY_SELF_DAMAGE)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            set caster = null
            set trig = null
            return false
        else
            set damage = LoadReal(HY, h, HY_KEY_DAMAGE)
            if count == 1 then
                call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(caster), 'h0B2', x, y, 0), 'BTLF', 1)
                call TriggerRegisterTimerEvent(trig, .1, true)
            elseif count == 10 then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
            call GBX(caster)
            set enumGroup = AllocationGroup(427)
            set TempUnit = caster
            call GroupEnumUnitsInArea(enumGroup, x, y, 325, Condition(function FilterLivingEnemyNonStructureNonWard))
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call UnitDamageTargetEx(caster, first, 1, damage)
                call GroupRemoveUnit(enumGroup, first)
            endloop
            if hasSelfDamage then
                call DealNonLethalSelfDamage(caster, damage / 2)
            endif
            call DeallocateGroup(enumGroup)
        endif
        set trig = null
        set enumGroup = null
        set caster = null
        return false
    endfunction

    function DarkPactOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        call SaveBoolean(HY, h, HY_KEY_SELF_DAMAGE, true)
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
            call SaveBoolean(HY, h, HY_KEY_SELF_DAMAGE, false)
        endif
        call TriggerRegisterTimerEvent(trig, 1.5, false)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnPulse))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DAMAGE, GetUnitAbilityLevel(caster, GetSpellAbilityId()) * 7.5)
        set trig = null
        set caster = null
    endfunction

endscope
