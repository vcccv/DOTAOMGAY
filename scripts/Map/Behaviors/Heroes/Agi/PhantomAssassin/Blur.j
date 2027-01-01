scope Blur

    globals
        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_TICKS = 34
        private constant integer HY_KEY_IS_BLURRED = 674
    endglobals

    private function ToggleBlurIndicator takes unit owner, boolean hasEnemy returns nothing
        if hasEnemy == false then
            call UnitRemoveAbility(owner, 'A13F')
            call UnitRemoveAbility(owner, 'B0A2')
        else
            call UnitAddPermanentAbility(owner, 'A13F')
        endif
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local group enumGroup
        local integer count = LoadInteger(HY, h, HY_KEY_TICKS)
        local boolean isBlurred = LoadBoolean(HY, h, HY_KEY_IS_BLURRED)
        set count = count + 1
        call SaveInteger(HY, h, HY_KEY_TICKS, count)
        if owner != null and IsUnitDeath(owner) == false and GetUnitAbilityLevel(owner, 'P239') > 0 then
            set TempUnit = owner
            set enumGroup = AllocationGroup(373)
            if not IsUnitBroken(owner) then
                call GroupEnumUnitsInArea(enumGroup, GetUnitX(owner), GetUnitY(owner), 1600, Condition(function DLX))
            else
                call GroupAddUnit(enumGroup, owner)
            endif
            if FirstOfGroup(enumGroup) != null then
                if isBlurred then
                    set isBlurred = false
                    call SaveBoolean(HY, h, HY_KEY_IS_BLURRED, isBlurred)
                    set count = 0
                    call SaveInteger(HY, h, HY_KEY_TICKS, count)
                else
                    set count = 0
                    call SaveInteger(HY, h, HY_KEY_TICKS, count)
                    // 4302 为全局共享模糊隐身状态键（与诡计之雾联动）
                    call SaveInteger(HY, GetHandleId(owner), 4302, 2)
                    call ToggleBlurIndicator(owner, true)
                    call SetUnitVertexColorEx(owner, -1, -1, -1, 255)
                    if GetUnitAbilityLevel(owner, 'A20S') == 0 then
                        call UnitSetUsesAltIcon(owner, false)
                    endif
                endif
            else
                if isBlurred == false then
                    set isBlurred = true
                    set count = 0
                    call SaveBoolean(HY, h, HY_KEY_IS_BLURRED, isBlurred)
                    call SaveInteger(HY, h, HY_KEY_TICKS, count)
                else
                    set count = 0
                    call SaveInteger(HY, h, HY_KEY_TICKS, count)
                    // 4302 为全局共享模糊隐身状态键（与诡计之雾联动）
                    call SaveInteger(HY, GetHandleId(owner), 4302, 1)
                    call ToggleBlurIndicator(owner, false)
                    call SetUnitVertexColorEx(owner, -1, -1, -1, 64)
                    call UnitSetUsesAltIcon(owner, IsPlayerEnemy(GetOwningPlayer(owner), LocalPlayer) and IsUnitFogged(owner, LocalPlayer) == false and IsPlayerObserverEx(LocalPlayer) == false)
                endif
            endif
            call DeallocateGroup(enumGroup)
            set enumGroup = null
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    function BlurOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        call EnableAttackEffectByTime(4, 99999)
        call SaveBoolean(HY, h, HY_KEY_IS_BLURRED, false)
        set trig = null
        set owner = null
    endfunction

endscope
