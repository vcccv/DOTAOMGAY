scope IceVortex

    //***************************************************************************
    //*
    //*  冰霜漩涡
    //*
    //***************************************************************************
    globals
        private integer VortexLevel

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_CENTER_X = 6
        private constant integer HY_KEY_CENTER_Y = 7
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_AFFECTED_GROUP = 340
        private constant real RADIUS = 275.
    endglobals

    private function RemoveIceVortexDebuffEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if DVX(target) then
            set target = null
            return
        endif
        if GetUnitAbilityLevel(target, 'A1HZ') > 0 then
            call UnitRemoveAbility(target, 'A1HZ')
            call UnitRemoveAbility(target, 'B0C5')
        endif
        if GetUnitAbilityLevel(target, 'A1I4') > 0 then
            call UnitRemoveAbility(target, 'A1I4')
            call UnitRemoveAbility(target, 'B0C5')
        endif
        if GetUnitAbilityLevel(target, 'A1I3') > 0 then
            call UnitRemoveAbility(target, 'A1I3')
            call UnitRemoveAbility(target, 'B0C5')
        endif
        if GetUnitAbilityLevel(target, 'A1I6') > 0 then
            call UnitRemoveAbility(target, 'A1I6')
            call UnitRemoveAbility(target, 'B0C5')
        endif

        set target = null
    endfunction

    private function ApplyIceVortexDebuffEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if DVX(target) then
            set target = null
            return
        endif
        if IsUnitMagicImmune(target) == false then
            if VortexLevel == 1 then
                if GetUnitAbilityLevel(target, 'A1HZ') == 0 then
                    call UnitRemoveAbility(target, 'B0C5')
                    call UnitAddPermanentAbility(target, 'A1HZ')
                endif
            elseif VortexLevel == 2 then
                if GetUnitAbilityLevel(target, 'A1I4') == 0 then
                    call UnitRemoveAbility(target, 'B0C5')
                    call UnitAddPermanentAbility(target, 'A1I4')
                endif
            elseif VortexLevel == 3 then
                if GetUnitAbilityLevel(target, 'A1I3') == 0 then
                    call UnitRemoveAbility(target, 'B0C5')
                    call UnitAddPermanentAbility(target, 'A1I3')
                endif
            elseif VortexLevel == 4 then
                if GetUnitAbilityLevel(target, 'A1I6') == 0 then
                    call UnitRemoveAbility(target, 'B0C5')
                    call UnitAddPermanentAbility(target, 'A1I6')
                endif
            endif
        endif

        set target = null
    endfunction

    private function IceVortexOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local group prevGroup = LoadGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP)
        local real x = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real y = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local group curGroup = AllocationGroup(422)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call ForGroup(prevGroup, function RemoveIceVortexDebuffEnum)
            call DeallocateGroup(curGroup)
            call DeallocateGroup(prevGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call ShowUnit(dummy, false)
            set t = null
            set caster = null
            set dummy = null
            set prevGroup = null
            set curGroup = null
            return false
        endif

        set VortexLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
        set TempUnit = caster
        call GroupEnumUnitsInArea(curGroup, x, y, RADIUS, Condition(function FilterLivingEnemyNonStructureNonWard))
        call GroupRemoveGroup(curGroup, prevGroup)
        call ForGroup(prevGroup, function RemoveIceVortexDebuffEnum)
        call ForGroup(curGroup, function ApplyIceVortexDebuffEnum)
        call SaveGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP, curGroup)
        call DeallocateGroup(prevGroup)

        set t = null
        set caster = null
        set dummy = null
        set prevGroup = null
        set curGroup = null
        return false
    endfunction

    function IceVortexOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'n0HQ', x, y, 0)
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        // 树木或单位可能使创建位置偏移。特效移回施法点，范围判定始终使用原坐标。
        call SetUnitPathing(dummy, false)
        call SetUnitX(dummy, x)
        call SetUnitY(dummy, y)
        call UnitApplyTimedLife(dummy, 'BTLF', 16)
        call TriggerRegisterTimerEvent(t, 0.1, true)
        call TriggerRegisterDeathEvent(t, dummy)
        call TriggerAddCondition(t, Condition(function IceVortexOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_CENTER_X, x)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, y)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP, AllocationGroup(423))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A1HS'))

        set caster = null
        set dummy = null
        set t = null
    endfunction

endscope
