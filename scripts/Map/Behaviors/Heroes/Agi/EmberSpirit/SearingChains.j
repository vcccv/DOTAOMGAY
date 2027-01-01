scope SearingChains

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function OnDamageTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer maxTicks = 2
        if level > 2 then
            set maxTicks = 3
        endif
        if GetTriggerEvalCount(trig) == maxTicks then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        call UnitDamageTargetEx(caster, target, 1, 20 + 20 * level)
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    function SearingChainsOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = LoadInteger(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_LEVEL)
        call UnitAddAbility(dummy, 'A2H4')
        call SetUnitAbilityLevel(dummy, 'A2H4', level)
        call IssueTargetOrderById(dummy, 852106, target)
        call TriggerAddCondition(trig, Condition(function OnDamageTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(trig, 0, false)
        call TriggerRegisterTimerEvent(trig, 1, true)
        set dummy = null
        set caster = null
        set target = null
        set trig = null
    endfunction

    function SearingChainsOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group enumGroup = AllocationGroup(467)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit target1 = null
        local unit target2 = null
        local unit target3 = null
        local integer picked = 0
        local unit candidate
        local trigger trig
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, x, y, 400, Condition(function DSX))
        loop
            exitwhen FirstOfGroup(enumGroup) == null or picked == 2
            set candidate = GroupPickRandomUnit(enumGroup)
            if candidate != null then
                if picked == 0 then
                    set target1 = candidate
                elseif picked == 1 then
                    set target2 = candidate
                elseif picked == 2 then
                    set target3 = candidate
                endif
                set picked = picked + 1
                call GroupRemoveUnit(enumGroup, candidate)
            endif
        endloop
        call DeallocateGroup(enumGroup)
        if target1 != null then
            set trig = LaunchMissileDummyById(caster, target1, 'h0E0', "SearingChainsOnMissileHit", 9000, false, true)
            call SaveInteger(HY, GetHandleId(trig), HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        endif
        if target2 != null then
            set trig = LaunchMissileDummyById(caster, target2, 'h0E0', "SearingChainsOnMissileHit", 9000, false, true)
            call SaveInteger(HY, GetHandleId(trig), HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        endif
        if target3 != null then
            set trig = LaunchMissileDummyById(caster, target3, 'h0E0', "SearingChainsOnMissileHit", 9000, false, true)
            call SaveInteger(HY, GetHandleId(trig), HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        endif
        set enumGroup = null
        set caster = null
        set candidate = null
        set target1 = null
        set target2 = null
        set target3 = null
        set trig = null
    endfunction

endscope
