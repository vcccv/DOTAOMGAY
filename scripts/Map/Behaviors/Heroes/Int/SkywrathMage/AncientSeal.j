scope AncientSeal

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function OnExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        call UnitRemoveAbility(target, 'A2HX')
        call UnitRemoveAbility(target, 'A2I0')
        call UnitRemoveAbility(target, 'A2HY')
        call UnitRemoveAbility(target, 'A2HZ')
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set target = null
        set trig = null
        return false
    endfunction

    private function Apply takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A2HN')
        local real duration = 2 + level
        local integer ampAbilId = 'A2HX'
        if level == 2 then
            set ampAbilId = 'A2I0'
        elseif level == 3 then
            set ampAbilId = 'A2HY'
        elseif level == 4 then
            set ampAbilId = 'A2HZ'
        endif
        call UnitAddPermanentAbility(target, ampAbilId)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(target), ampAbilId, false)
        call TriggerRegisterTimerEvent(trig, duration, false)
        call TriggerAddCondition(trig, Condition(function OnExpired))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        set caster = null
        set target = null
        set trig = null
    endfunction

    function AncientSealOnSpellEffect takes nothing returns nothing
        if IsUnitType(GetSpellTargetUnit(), UNIT_TYPE_HERO) and not UnitHasSpellShield(GetSpellTargetUnit()) then
            call Apply()
        endif
    endfunction

endscope
