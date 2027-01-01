scope ElectricVortex

    //***************************************************************************
    //*
    //*  电子涡流
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function ElectricVortexPullOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real nextX = GetUnitX(target) - 5 * Cos(angle)
        local real nextY = GetUnitY(target) - 5 * Sin(angle)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real originX = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real originY = LoadReal(HY, h, HY_KEY_ORIGIN_Y)

        if (originX - nextX) * (originX - nextX) + (originY - nextY) * (originY - nextY) < 100 then
            set nextX = originX
            set nextY = originY
        endif
        call SetUnitX(target, nextX)
        call SetUnitY(target, nextY)

        if GetTriggerEvalCount(t) == 10 + 10 * level or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set target = null
        return false
    endfunction

    private function ApplyElectricVortexToTarget takes unit caster, unit target, real originX, real originY, integer level returns nothing
        local unit dummy = null
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        if IsUnitType(target, UNIT_TYPE_HERO) then
            set dummy = CreateUnit(GetOwningPlayer(target), 'u00X', originX, originY, GetUnitFacing(caster))
        else
            set dummy = CreateUnit(GetOwningPlayer(caster), 'u00X', originX, originY, GetUnitFacing(caster))
        endif

        call TriggerRegisterTimerEvent(t, 0.05, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function ElectricVortexPullOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_ANGLE, Atan2(GetUnitY(target) - originY, GetUnitX(target) - originX) * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, originX * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, originY * 1.)
        call UnitAddPermanentAbility(dummy, 'A14Q')
        call SetUnitAbilityLevel(dummy, 'A14Q', level)
        if GetUnitAbilityLevel(target, 'B0AD') == 1 then
            call UnitRemoveAbility(target, 'B0AD')
        endif
        call IssueTargetOrderById(dummy, 852480, target)
        call UnitApplyTimedLife(dummy, 'BTLF', 0.5 + 0.5 * level)

        set dummy = null
        set t = null
    endfunction

    private function ElectricVortexAreaFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitEnemy(TempUnit, GetOwningPlayer(candidate)) and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit)) and IsAliveNotStrucNotWard(candidate) and not IsUnitMagicImmune(candidate)
        set candidate = null
        return ok
    endfunction

    function ElectricVortexOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit target
        local group g = null

        // 如果是马甲放的，设置为主人单位
        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        // 在过滤马甲单位后再获取技能等级，否则会导致多重施法失败
        set level = GetUnitAbilityLevel(caster, 'A14R')
        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A3WT')
            set g = AllocationGroup(166)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, x, y, 250. + level * 50., Condition(function ElectricVortexAreaFilter))
            loop
                set target = FirstOfGroup(g)
                exitwhen target == null
                if GetUnitTypeId(target) != 'n00L' then
                    call ApplyElectricVortexToTarget(caster, target, x, y, level)
                    call UnitDamageTargetEx(caster, target, 1, level * 40 + 40)
                endif
                call GroupRemoveUnit(g, target)
            endloop
            call DeallocateGroup(g)
            set g = null
        else
            set target = GetSpellTargetUnit()
            if GetUnitTypeId(target) != 'n00L' and UnitHasSpellShield(target) == false then
                call ApplyElectricVortexToTarget(caster, target, x, y, level)
                call UnitDamageTargetEx(caster, target, 1, level * 40 + 40)
            endif
        endif

        set caster = null
        set target = null
    endfunction

endscope
