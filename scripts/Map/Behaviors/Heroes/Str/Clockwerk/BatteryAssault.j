scope BatteryAssault

    globals
        private constant integer BATTERY_SHRAPNEL_ABILITY_ID = 'A0Z7'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 14
    endglobals

    private function IsValidTarget takes nothing returns boolean
        return FilterNonMagicImmuneEnemyNotAncientOrBear() and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit))
    endfunction

    private function FireShrapnel takes unit caster, integer level returns nothing
        local group g = AllocationGroup(154)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit target
        local unit dummy

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 275, Condition(function IsValidTarget))
        set target = GroupPickRandomUnit(g)
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\FlakCannons\\FlakTarget.mdl", caster, "origin"))
        if target != null then
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
            call UnitAddPermanentAbility(dummy, BATTERY_SHRAPNEL_ABILITY_ID)
            call SetUnitAbilityLevel(dummy, BATTERY_SHRAPNEL_ABILITY_ID, level)
            call IssueTargetOrderById(dummy, 852095, target)
            set dummy = null
        endif

        set g = null
        set target = null
    endfunction

    private function OnPulseTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer count = GetTriggerEvalCount(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        if count > 14 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call FireShrapnel(caster, LoadInteger(HY, h, HY_KEY_LEVEL))
        endif

        set t = null
        set caster = null
        return false
    endfunction

    function BatteryAssaultOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()

        call TriggerRegisterTimerEvent(t, .7, true)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function OnPulseTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TriggerEvaluate(t)

        set t = null
        set caster = null
    endfunction

endscope
