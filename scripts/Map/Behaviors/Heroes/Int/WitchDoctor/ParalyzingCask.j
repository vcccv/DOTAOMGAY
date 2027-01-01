scope ParalyzingCask

    globals
        private constant integer HY_KEY_FROM_UNIT = -1
        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_REMAINING_BOUNCES = 1
        private constant integer HY_KEY_IS_REFLECTED = 0
    endglobals

    private function FindNextTarget takes unit caster, unit fromUnit returns unit
        local group g = AllocationGroup(419)
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(fromUnit), GetUnitY(fromUnit), 600, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        call GroupRemoveUnit(g, fromUnit)
        set TempUnit = GroupPickRandomUnit(g)
        call DeallocateGroup(g)
        set g = null
        return TempUnit
    endfunction

    private function OnImpact takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == dummy then
                if LoadUnitHandle(HY, h, HY_KEY_FROM_UNIT) == LoadUnitHandle(HY, h, HY_KEY_CASTER) then
                    if GetUnitAbilityLevel(target, 'A3E9') == 1 and not IsUnitMagicImmune(caster) and LoadBoolean(HY, h, HY_KEY_IS_REFLECTED) == false then
                        if UnitHasSpellShield(caster) == false then
                            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                            call SaveInteger(OtherHashTable2, 'A3E9', 0, LoadInteger(HY, h, HY_KEY_LEVEL))
                            call ExecuteFunc("ParalyzingCaskOnReflect")
                        else
                            call UnitRemoveSpellShield(caster)
                        endif
                    endif
                endif
                if IsUnitType(target, UNIT_TYPE_HERO) or C_X(target) then
                    call CommonUnitAddStun(target, 1, false)
                    call UnitDamageTargetEx(caster, target, 1, 75)
                else
                    call CommonUnitAddStun(target, 5, false)
                    call UnitDamageTargetEx(caster, target, 1, 50 + 25 * LoadInteger(HY, h, HY_KEY_LEVEL))
                endif
                if LoadInteger(HY, h, HY_KEY_REMAINING_BOUNCES) > 0 then
                    call SaveUnitHandle(OtherHashTable2, 'cask', 0, target)
                    call RemoveSavedHandle(OtherHashTable2, 'cask', 1)
                    call SaveUnitHandle(OtherHashTable2, 'cask', 2, caster)
                    call SaveInteger(OtherHashTable2, 'cask', 0, LoadInteger(HY, h, HY_KEY_LEVEL))
                    call SaveInteger(OtherHashTable2, 'cask', 1, LoadInteger(HY, h, HY_KEY_REMAINING_BOUNCES))
                    call SaveBoolean(OtherHashTable2, 'cask', 0, LoadBoolean(HY, h, HY_KEY_IS_REFLECTED))
                    call ExecuteFunc("ParalyzingCaskOnBounce")
                else
                    call FlushChildHashtable(OtherHashTable2, 'cask')
                endif
                call DestroyTrigger(trig)
                call FlushChildHashtable(HY, h)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set dummy = null
        set target = null
        set caster = null
        set trig = null
        return false
    endfunction

    private function LaunchBounce takes unit caster, unit fromUnit, unit nextTarget, integer level, integer bounces, boolean isReflected returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummyCaster = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(fromUnit), GetUnitY(fromUnit), 0)
        call TriggerRegisterUnitEvent(trig, nextTarget, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(trig, 15, false)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummyCaster)
        call SaveUnitHandle(HY, h, HY_KEY_FROM_UNIT, fromUnit)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, nextTarget)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)
        call SaveInteger(HY, h, HY_KEY_REMAINING_BOUNCES, bounces - 1)
        call TriggerAddCondition(trig, Condition(function OnImpact))
        call UnitAddAbility(dummyCaster, 'A0WY')
        call B0R(dummyCaster, nextTarget, 852095)
        set trig = null
        set dummyCaster = null
    endfunction

    function ParalyzingCaskOnBounce takes nothing returns nothing
        local unit fromUnit = LoadUnitHandle(OtherHashTable2, 'cask', 0)
        local unit nextTarget = LoadUnitHandle(OtherHashTable2, 'cask', 1)
        local unit caster = LoadUnitHandle(OtherHashTable2, 'cask', 2)
        local integer level = LoadInteger(OtherHashTable2, 'cask', 0)
        local integer bounces = LoadInteger(OtherHashTable2, 'cask', 1)
        if nextTarget == null then
            set nextTarget = FindNextTarget(caster, fromUnit)
        endif
        if nextTarget != null then
            call LaunchBounce(caster, fromUnit, nextTarget, level, bounces, LoadBoolean(OtherHashTable2, 'cask', 0))
        endif
        set fromUnit = null
        set nextTarget = null
        set caster = null
    endfunction

    private function StartCask takes unit caster, unit target, integer level, boolean isReflected returns nothing
        call SaveUnitHandle(OtherHashTable2, 'cask', 0, caster)
        call SaveUnitHandle(OtherHashTable2, 'cask', 1, target)
        call SaveUnitHandle(OtherHashTable2, 'cask', 2, caster)
        call SaveInteger(OtherHashTable2, 'cask', 0, level)
        call SaveInteger(OtherHashTable2, 'cask', 1, level * 2 + 1)
        call SaveBoolean(OtherHashTable2, 'cask', 0, isReflected)
        call ParalyzingCaskOnBounce()
    endfunction

    function ParalyzingCaskOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartCask(GetTriggerUnit(), GetSpellTargetUnit(), GetUnitAbilityLevel(GetTriggerUnit(), 'A0NM'), false)
        endif
    endfunction

    function ParalyzingCaskOnReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)
        call PlayLotusReflectEffect(caster)
        call StartCask(caster, target, level, true)
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
        set caster = null
        set target = null
    endfunction

endscope
