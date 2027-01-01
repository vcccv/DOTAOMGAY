scope Chronosphere

    globals
        private constant integer HY_KEY_OWNER_PLAYER = 0
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_MAX_TICKS = 6
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TRUESIGHT_DUMMY = 18
        private constant integer HY_KEY_SPHERE_UNIT = 19
        private constant integer HY_KEY_TICKS = 28
        private constant integer HY_KEY_FROZEN_GROUP = 220
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit sphereUnit = LoadUnitHandle(HY, h, HY_KEY_SPHERE_UNIT)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group frozenGroup = LoadGroupHandle(HY, h, HY_KEY_FROZEN_GROUP)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        local real tx = GetUnitX(sphereUnit)
        local real ty = GetUnitY(sphereUnit)
        local group enumGroup = null
        local integer maxTicks = LoadInteger(HY, h, HY_KEY_MAX_TICKS)
        local unit first
        local real area = 425.

        if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if GetUnitDistanceEx(caster, sphereUnit) < area then
                call UnitAddBuffByPolarity(caster, caster, 'B0J1', level, 5., true, BUFF_LEVEL3)
                call UnitUpdateNoLimitMoveSpeed(caster)
            else
                call UnitRemoveAbility(caster, 'B0J1')
                call UnitUpdateNoLimitMoveSpeed(caster)
            endif

            set enumGroup = AllocationGroup(329)
            call GroupAddGroupFast(frozenGroup, enumGroup)
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)

                if not IsUnitInRangeXY(first, tx, ty, area) then
                    call GroupRemoveUnit(frozenGroup, first)
                    call UnitDecStunCount(first)
                    call SetUnitTimeScale(first, 1.)
                endif
            endloop

            call GroupEnumUnitsInRange(enumGroup, tx, ty, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)

                // 存活，不在单位组，非自己单位，非中立被动单位
                if IsUnitInRangeXY(first, tx, ty, area) and UnitAlive(first) and not IsUnitCourier(first) and not IsUnitInGroup(first, frozenGroup) and not IsUnitOwnedByPlayer(first, GetOwningPlayer(caster)) and GetOwningPlayer(first) != NEUTRAL_PASSIVE_PLAYER then
                    call GroupAddUnit(frozenGroup, first)
                    call UnitIncStunCount(first)
                    call SetUnitTimeScale(first, 0.)
                endif
            endloop
            call DeallocateGroup(enumGroup)
        endif
        if ticks > maxTicks then
            if not IsGameEnd then
                loop
                    set first = FirstOfGroup(frozenGroup)
                    exitwhen first == null
                    call GroupRemoveUnit(frozenGroup, first)

                    call UnitDecStunCount(first)
                    call SetUnitTimeScale(first, 1.)
                endloop
            endif
            call UnitRemoveAbility(caster, 'B0J1')
            call UnitUpdateNoLimitMoveSpeed(caster)

            call KillUnit(sphereUnit)
            call RemoveUnit(sphereUnit)
            call KillUnit(LoadUnitHandle(HY, h, HY_KEY_TRUESIGHT_DUMMY))
            call DeallocateGroup(frozenGroup)

            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set sphereUnit = null
        set caster = null
        set frozenGroup = null
        set enumGroup = null
        return false
    endfunction

    function ChronosphereOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local unit sphereUnit = CreateUnit(GetOwningPlayer(caster), 'u00L', tx, ty, 0)
        local integer h
        local trigger trig
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', tx, ty, 0)
        // 反隐真视马甲
        call UnitAddAbility(dummy, 'A21K')
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_SPHERE_UNIT, sphereUnit)
        call SaveUnitHandle(HY, h, HY_KEY_TRUESIGHT_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveGroupHandle(HY, h, HY_KEY_FROZEN_GROUP, AllocationGroup(330))
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        if GetUnitAbilityLevel(caster, 'A1D7') > 0 then
            call SaveInteger(HY, h, HY_KEY_MAX_TICKS, 33 + level * 2)
        else
            call SaveInteger(HY, h, HY_KEY_MAX_TICKS, 28 + level * 2)
        endif
        call SavePlayerHandle(HY, h, HY_KEY_OWNER_PLAYER, GetOwningPlayer(caster))
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerRegisterTimerEvent(trig, 0, false)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call UnitAddAbility(sphereUnit, 'A45D')
        set caster = null
        set sphereUnit = null
        set trig = null
        set dummy = null
    endfunction

endscope
