scope SandStorm

    globals
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_STORM_FX_1 = 379
        private constant integer HY_KEY_STORM_FX_2 = 380
        private constant integer HY_KEY_STORM_FX_3 = 381
        private constant integer HY_KEY_STORM_FX_4 = 382
        private constant integer HY_KEY_INVIS_STATE = 4299
    endglobals

    private function OnFadeExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if (LoadInteger(HY, GetHandleId(caster), HY_KEY_INVIS_STATE) == 1) == false then
            call UnitRemoveAbility(caster, 'B04R')
        endif
        call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_STORM_FX_1))
        call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_STORM_FX_2))
        call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_STORM_FX_3))
        call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_STORM_FX_4))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    private function StartFadeOut takes unit caster, integer level, unit fx1, unit fx2, unit fx3, unit fx4 returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real fadeDelay = 1.5
        call SaveInteger(HY, GetHandleId(caster), HY_KEY_INVIS_STATE, 2)
        call TriggerRegisterTimerEvent(trig, fadeDelay, false)
        call TriggerAddCondition(trig, Condition(function OnFadeExpired))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_1, fx1)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_2, fx2)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_3, fx3)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_4, fx4)
        set trig = null
    endfunction

    private function OnEnumDamage takes nothing returns boolean
        if IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit()) and IsNotAncientOrBear(GetFilterUnit()) then
            call UnitDamageTargetEx(TempUnit, GetFilterUnit(), 1, TempReal1)
        endif
        return false
    endfunction

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit fx1 = LoadUnitHandle(HY, h, HY_KEY_STORM_FX_1)
        local unit fx2 = LoadUnitHandle(HY, h, HY_KEY_STORM_FX_2)
        local unit fx3 = LoadUnitHandle(HY, h, HY_KEY_STORM_FX_3)
        local unit fx4 = LoadUnitHandle(HY, h, HY_KEY_STORM_FX_4)
        local integer level = GetUnitAbilityLevel(caster, 'A0H0')
        local integer evalCount = GetTriggerEvalCount(trig)
        local group g
        local integer radius = 525
        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST or evalCount > level * 40 then
            call StartFadeOut(caster, level, fx1, fx2, fx3, fx4)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set g = AllocationGroup(386)
            set TempUnit = caster
            set TempReal1 = level * 25. / 2.
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), radius, Condition(function OnEnumDamage))
            call DeallocateGroup(g)
        endif
        set trig = null
        set caster = null
        set fx1 = null
        set fx2 = null
        set fx3 = null
        set fx4 = null
        set g = null
        return false
    endfunction

    function SandStormOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit fx1 = CreateUnit(GetOwningPlayer(caster), 'e00Q', GetUnitX(caster) + 150, GetUnitY(caster) + 150, 0)
        local unit fx2 = CreateUnit(GetOwningPlayer(caster), 'e00Q', GetUnitX(caster) + 150, GetUnitY(caster) - 150, 0)
        local unit fx3 = CreateUnit(GetOwningPlayer(caster), 'e00Q', GetUnitX(caster) - 150, GetUnitY(caster) + 150, 0)
        local unit fx4 = CreateUnit(GetOwningPlayer(caster), 'e00Q', GetUnitX(caster) - 150, GetUnitY(caster) - 150, 0)
        local integer level = GetUnitAbilityLevel(caster, 'A0H0')
        local unit dummyCaster = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        call UnitAddAbility(fx1, 'A45U')
        call UnitAddAbility(fx1, 'A45V')
        call UnitAddAbility(fx2, 'A45U')
        call UnitAddAbility(fx2, 'A45V')
        call UnitAddAbility(fx3, 'A45U')
        call UnitAddAbility(fx3, 'A45V')
        call UnitAddAbility(fx4, 'A45U')
        call UnitAddAbility(fx4, 'A45V')
        call SaveInteger(HY, GetHandleId(caster), HY_KEY_INVIS_STATE, 1)
        call UnitAddPermanentAbility(dummyCaster, 'A0HO')
        call SetUnitAbilityLevel(dummyCaster, 'A0HO', level)
        call IssueTargetOrderById(dummyCaster, 852069, caster)
        call TriggerRegisterTimerEvent(trig, .5, true)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(trig, Condition(function OnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_1, fx1)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_2, fx2)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_3, fx3)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_FX_4, fx4)
        call SetUnitTimeScale(fx1, 0)
        call SetUnitTimeScale(fx2, 0)
        call SetUnitTimeScale(fx3, 0)
        call SetUnitTimeScale(fx4, 0)
        set trig = null
        set caster = null
        set dummyCaster = null
        set fx1 = null
        set fx2 = null
        set fx3 = null
        set fx4 = null
    endfunction

endscope
