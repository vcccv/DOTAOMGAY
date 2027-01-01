
scope IceWall

    globals
        constant integer SKILL_INDEX_ICE_WALL = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_QUAS, 3)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_CENTER_X = 6
        private constant integer HY_KEY_CENTER_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DURATION = 57
        private constant integer HY_KEY_FACING = 137
        private constant integer HY_KEY_SLOW_UNTIL = 681
    endglobals

    private function GetSlowAbilityId takes unit caster returns integer
        local integer level = GetUnitAbilityLevel(caster, 'Z606') + 1
        if level == 1 then
            return 'A230'
        elseif level == 2 then
            return 'A22Z'
        elseif level == 3 then
            return 'A22Y'
        elseif level == 4 then
            return 'A22U'
        elseif level == 5 then
            return 'A22V'
        elseif level == 6 then
            return 'A22W'
        elseif level == 7 then
            return 'A22X'
        endif
        return 'A230'
    endfunction

    private function ClearSlowAbilities takes unit target returns nothing
        call UnitRemoveAbility(target, 'A230')
        call UnitRemoveAbility(target, 'A22Z')
        call UnitRemoveAbility(target, 'A22Y')
        call UnitRemoveAbility(target, 'A22U')
        call UnitRemoveAbility(target, 'A22V')
        call UnitRemoveAbility(target, 'A22W')
        call UnitRemoveAbility(target, 'A22X')
        call UnitRemoveAbility(target, 'B08Z')
    endfunction

    private function OnSlowExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real slowUntil = LoadReal(HY, GetHandleId(target), HY_KEY_SLOW_UNTIL)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or slowUntil < GetGameTime() then
            call ClearSlowAbilities(target)
        endif
        set trig = null
        set target = null
        return false
    endfunction

    private function OnEnumApplySlow takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = GetEnumUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real slowUntil = LoadReal(HY, GetHandleId(target), HY_KEY_SLOW_UNTIL)
        if slowUntil < GetGameTime() then
            call UnitAddPermanentAbility(target, GetSlowAbilityId(caster))
        endif
        call SaveReal(HY, GetHandleId(target), HY_KEY_SLOW_UNTIL, (GetGameTime() + 2) * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call TriggerRegisterTimerEvent(trig, 2.01, false)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnSlowExpired))
        set trig = null
        set caster = null
        set target = null
    endfunction

    private function OnWallTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real sx = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real sy = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local real facing = LoadReal(HY, h, HY_KEY_FACING)
        local real duration = LoadReal(HY, h, HY_KEY_DURATION)
        local real x
        local real y
        local integer i = 1
        local integer count = GetTriggerEvalCount(trig)
        local group g
        if count * .1 > duration then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set g = AllocationGroup(339)
            set TempUnit = caster
            loop
            exitwhen i > 7
                set x = sx + 80 * i * Cos((facing + 90) * bj_DEGTORAD)
                set y = sy + 80 * i * Sin((facing + 90) * bj_DEGTORAD)
                call GroupEnumUnitsInArea(g, x, y, 105, Condition(function FilterNonMagicImmuneLivingEnemy))
                call ForGroup(g, function OnEnumApplySlow)
                set x = sx + 80 * i * Cos((facing - 90) * bj_DEGTORAD)
                set y = sy + 80 * i * Sin((facing - 90) * bj_DEGTORAD)
                call GroupEnumUnitsInArea(g, x, y, 105, Condition(function FilterNonMagicImmuneLivingEnemy))
                call ForGroup(g, function OnEnumApplySlow)
                set i = i + 1
            endloop
            call DeallocateGroup(g)
            set g = null
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    // 寒冰之墙
    function IceWallOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real facing = GetUnitFacing(caster)
        local integer i = 1
        local unit dummy
        local real x
        local real y
        local real sx = GetUnitX(caster) + 225 * Cos(facing * bj_DEGTORAD)
        local real sy = GetUnitY(caster) + 225 * Sin(facing * bj_DEGTORAD)
        local integer level = GetUnitAbilityLevel(caster, 'Z606')
        local real duration = 1.5 + 2 * level
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
            set facing = GetRandomReal(0, 360)
            set sx = GetUnitX(caster) + 225 * Cos(facing * bj_DEGTORAD)
            set sy = GetUnitY(caster) + 225 * Sin(facing * bj_DEGTORAD)
        endif
        loop
        exitwhen i > 7
            set x = sx + 80 * i * Cos((facing + 90) * bj_DEGTORAD)
            set y = sy + 80 * i * Sin((facing + 90) * bj_DEGTORAD)
            set dummy = CreateUnit(GetOwningPlayer(caster), 'u00O', x, y, GetRandomReal(0, 360))
            call SetUnitAbilityLevel(dummy, 'A0XN', level)
            call SetUnitAnimation(dummy, "birth")
            call QueueUnitAnimation(dummy, "stand")
            call UnitApplyTimedLife(dummy, 'BTLF', duration)
            set x = sx + 80 * i * Cos((facing - 90) * bj_DEGTORAD)
            set y = sy + 80 * i * Sin((facing - 90) * bj_DEGTORAD)
            set dummy = CreateUnit(GetOwningPlayer(caster), 'u00O', x, y, GetRandomReal(0, 360))
            call SetUnitAbilityLevel(dummy, 'A0XN', level)
            call SetUnitAnimation(dummy, "birth")
            call QueueUnitAnimation(dummy, "stand")
            call UnitApplyTimedLife(dummy, 'BTLF', duration)
            set i = i + 1
        endloop
        call TriggerAddCondition(trig, Condition(function OnWallTick))
        call TriggerRegisterTimerEvent(trig, .1, true)
        call SaveReal(HY, h, HY_KEY_CENTER_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_FACING, facing * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DURATION, duration * 1.)
        set dummy = null
        set caster = null
        set trig = null
    endfunction

endscope
