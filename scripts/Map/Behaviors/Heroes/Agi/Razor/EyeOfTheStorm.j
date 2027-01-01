scope EyeOfTheStorm

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_AFFECTED_COUNT = 136
        private constant integer HY_KEY_AFFECTED_BASE = 2200

        private unit s_lowestTarget = null
        private real s_lowestLife = 0.
        private integer s_activeHandleId = 0
    endglobals

    private function ClearArmorReductions takes integer h returns nothing
        local integer i = 1
        local integer count = LoadInteger(HY, h, HY_KEY_AFFECTED_COUNT)
        local unit target
        if count == 0 then
            return
        endif
        loop
            exitwhen i > count
            set target = LoadUnitHandle(HY, h, HY_KEY_AFFECTED_BASE + i)
            call UnitRemoveAbility(target, O4[0])
            call UnitRemoveAbility(target, O4[1])
            call UnitRemoveAbility(target, O4[2])
            call UnitRemoveAbility(target, O4[3])
            call UnitRemoveAbility(target, O4[4])
            call UnitRemoveAbility(target, O4[5])
            set i = i + 1
        endloop
        set target = null
    endfunction

    private function TrackAffectedTarget takes unit target, integer h returns nothing
        local integer count = LoadInteger(HY, h, HY_KEY_AFFECTED_COUNT)
        set count = count + 1
        call SaveInteger(HY, h, HY_KEY_AFFECTED_COUNT, count)
        call SaveUnitHandle(HY, h, HY_KEY_AFFECTED_BASE + count, target)
    endfunction

    private function GetArmorReductionStacks takes unit target returns integer
        return GetUnitAbilityLevel(target, O4[0]) * 1 + GetUnitAbilityLevel(target, O4[1]) * 2 + GetUnitAbilityLevel(target, O4[2]) * 4 + GetUnitAbilityLevel(target, O4[3]) * 8 + GetUnitAbilityLevel(target, O4[4]) * 16
    endfunction

    private function SetArmorReductionStacks takes unit target, integer stacks returns nothing
        local integer array bits
        local integer value = stacks
        local integer quotient = 1
        local integer i = 0
        local integer maxBit
        if stacks < 1 then
            call UnitRemoveAbility(target, O4[0])
            call UnitRemoveAbility(target, O4[1])
            call UnitRemoveAbility(target, O4[2])
            call UnitRemoveAbility(target, O4[3])
            call UnitRemoveAbility(target, O4[4])
            call UnitRemoveAbility(target, O4[5])
            return
        endif
        loop
            exitwhen quotient == 0
            set quotient = value / 2
            set bits[i] = value - quotient * 2
            set value = quotient
            set i = i + 1
        endloop
        set maxBit = i
        set i = 0
        loop
            exitwhen i > maxBit
            if bits[i] == 1 then
                call UnitAddPermanentAbility(target, O4[i])
            else
                call UnitRemoveAbility(target, O4[i])
            endif
            set i = i + 1
        endloop
    endfunction

    private function AddArmorReductionStack takes unit target, integer delta returns nothing
        if IsUnitType(target, UNIT_TYPE_STRUCTURE) == false then
            call SetArmorReductionStacks(target, delta + GetArmorReductionStacks(target))
            call TrackAffectedTarget(target, s_activeHandleId)
        endif
    endfunction

    private function StrikeTarget takes unit caster, unit dummy, unit target, integer level returns nothing
        call IssueTargetOrderById(dummy, 852119, target)
        call IOX(I_X(caster), target, 2, (50 + 25 * level) / 2, .3)
        call AddArmorReductionStack(target, 1)
    endfunction

    private function NormalTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        if IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit)) and IsUnitEnemy(TempUnit, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and GetUnitTypeId(candidate) != 'n00L' then
            if GetWidgetLife(candidate) < s_lowestLife then
                set s_lowestLife = GetWidgetLife(candidate)
                set s_lowestTarget = candidate
            endif
        endif
        set candidate = null
        return false
    endfunction

    private function ScepterTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        if IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit)) and IsUnitEnemy(TempUnit, GetOwningPlayer(candidate)) and (not IsUnitWard(candidate) and IsUnitDeath(candidate) == false) and GetUnitTypeId(candidate) != 'emow' and GetUnitTypeId(candidate) != 'uzig' and GetUnitTypeId(candidate) != 'n00L' then
            if GetWidgetLife(candidate) < s_lowestLife then
                set s_lowestLife = GetWidgetLife(candidate)
                set s_lowestTarget = candidate
            endif
        endif
        set candidate = null
        return false
    endfunction

    private function StrikeLowestLifeTarget takes unit caster, unit dummy, integer level returns nothing
        local group enumGroup = AllocationGroup(383)
        set s_lowestTarget = null
        set s_lowestLife = 999999
        set TempUnit = caster
        if GetUnitAbilityLevel(caster, 'A1UV') > 0 then
            call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 500, Condition(function ScepterTargetFilter))
        else
            call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 500, Condition(function NormalTargetFilter))
        endif
        call DeallocateGroup(enumGroup)
        if s_lowestTarget != null then
            call StrikeTarget(caster, dummy, s_lowestTarget, level)
        endif
        set enumGroup = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer count = GetTriggerEvalCount(trig)
        local real intervalTicks
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call ClearArmorReductions(h)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            if GetTriggerUnit() == caster then
                call KillUnit(dummy)
            endif
        else
            if GetUnitAbilityLevel(caster, 'A1UV') > 0 then
                if level == 1 then
                    set intervalTicks = .6
                elseif level == 2 then
                    set intervalTicks = .5
                else
                    set intervalTicks = .4
                endif
            else
                if level == 1 then
                    set intervalTicks = .7
                elseif level == 2 then
                    set intervalTicks = .6
                else
                    set intervalTicks = .5
                endif
            endif
            set intervalTicks = intervalTicks / .05
            if ModuloInteger(count, R2I(intervalTicks)) == 0 or count == 1 then
                set s_activeHandleId = h
                call StrikeLowestLifeTarget(caster, dummy, level)
            endif
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
        endif
        set trig = null
        set caster = null
        set dummy = null
        return false
    endfunction

    function EyeOfTheStormOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A1AO') + GetUnitAbilityLevel(caster, 'A1UV')
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'h081', GetUnitX(caster), GetUnitY(caster), 0)
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        call UnitApplyTimedLife(dummy, 'BTLF', 30)
        call SetUnitAbilityLevel(dummy, 'A1DJ', level)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterDeathEvent(trig, dummy)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        set caster = null
        set dummy = null
        set trig = null
    endfunction

    // O4 全局数组被 war3map.j 驱散/死亡清理逻辑共享引用，需保留在全局区
    function EyeOfTheStormOnHeroInit takes nothing returns nothing
        set O4[0] = 'A1DK'
        set O4[1] = 'A1DL'
        set O4[2] = 'A1DN'
        set O4[3] = 'A1DM'
        set O4[4] = 'A1DO'
    endfunction

endscope
