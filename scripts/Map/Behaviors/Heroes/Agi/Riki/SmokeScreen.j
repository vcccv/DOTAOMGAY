scope SmokeScreen

    globals
        private constant integer SMOKE_SCREEN_ABILITY_ID = 'A0RG'
        private constant integer TURN_SLOW_IMMUNE_BUFF_ID = 'B0BS'

        private constant integer HY_KEY_AFFECTED_GROUP = 0
        private constant integer HY_KEY_TICK_COUNT = 0
        private constant integer HY_KEY_CENTER_X = 0
        private constant integer HY_KEY_CENTER_Y = 1
        private constant integer HY_KEY_CASTER = 1
        private constant integer HY_KEY_LEVEL = 5
    endglobals

    private function OnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local group affectedGroup = LoadGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP)
        local group enumGroup
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT)
        local unit first

        if tickCount < 60 then
            set enumGroup = AllocationGroup(259)
            set TempUnit = LoadUnitHandle(HY, h, HY_KEY_CASTER)
            call GroupEnumUnitsInArea(enumGroup, LoadReal(HY, h, HY_KEY_CENTER_X), LoadReal(HY, h, HY_KEY_CENTER_Y), 250 + 25 * (LoadInteger(HY, h, HY_KEY_LEVEL) - 1), Condition(function FilterNonMagicImmuneLivingEnemy))
            loop
                set first = FirstOfGroup(affectedGroup)
            exitwhen first == null
                call SetUnitTurnSpeed(first, GetUnitDefaultTurnSpeed(first))
                call GroupRemoveUnit(affectedGroup, first)
            endloop
            loop
                set first = FirstOfGroup(enumGroup)
            exitwhen first == null
                if GetUnitAbilityLevel(first, TURN_SLOW_IMMUNE_BUFF_ID) == 0 then
                    call GroupAddUnit(affectedGroup, first)
                    call SetUnitTurnSpeed(first, GetUnitDefaultTurnSpeed(first) * .7)
                endif
                call GroupRemoveUnit(enumGroup, first)
            endloop
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount + 1)
            call DeallocateGroup(enumGroup)
        else
            loop
                set first = FirstOfGroup(affectedGroup)
            exitwhen first == null
                if GetUnitAbilityLevel(first, TURN_SLOW_IMMUNE_BUFF_ID) == 0 then
                    call SetUnitTurnSpeed(first, GetUnitDefaultTurnSpeed(first))
                endif
                call GroupRemoveUnit(affectedGroup, first)
            endloop
            call DeallocateGroup(affectedGroup)
            call FlushChildHashtable(HY, h)
            call PauseTimer(t)
            call DestroyTimer(t)
        endif

        set t = null
        set affectedGroup = null
        set first = null
        set enumGroup = null
    endfunction

    function SmokeScreenOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e003', x, y, 0)
        local integer level = GetUnitAbilityLevel(caster, SMOKE_SCREEN_ABILITY_ID)
        local real scale = (83 + 17 * level) * .01
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)

        call TimerStart(t, .1, true, function OnTick)
        call SaveGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP, AllocationGroup(260))
        call SaveReal(HY, h, HY_KEY_CENTER_X, x)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, y)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        set t = null

        call SetUnitVertexColor(dummy, 255, 255, 255, 150)
        call UnitApplyTimedLife(dummy, 'BTLF', 6)
        call SetUnitScale(dummy, scale, scale, scale)
        if IsPlayerScourge(GetOwningPlayer(caster)) then
            call UnitAddPermanentAbility(dummy, 'A019')
            call SetUnitAbilityLevel(dummy, 'A019', level)
        else
            call UnitAddPermanentAbility(dummy, 'A0E7')
            call SetUnitAbilityLevel(dummy, 'A0E7', level)
        endif
        call EnableAttackEffectByTime(B, 8.)
        set F = level
        call IssuePointOrderById(dummy, 852473, x, y)

        set caster = null
        set dummy = null
    endfunction

endscope
