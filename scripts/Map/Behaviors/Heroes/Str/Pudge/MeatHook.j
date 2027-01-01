scope MeatHook

    //***************************************************************************
    //*
    //*  肉钩
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MEAT_HOOK = GetHeroSKillIndexBySlot(HERO_INDEX_PUDGE, 1)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_RETRACT_TRIG = 11
        private constant integer HY_KEY_DISTANCE = 12
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TRAVELED = 20
        private constant integer HY_KEY_SEG_COUNT = 376
        private constant integer HY_KEY_IS_DRAGGING = 377
        private constant integer HY_KEY_CHAIN_BASE = 2100
    endglobals

    private function ApplyHookImpact takes unit caster, unit target returns nothing
        local unit stunDummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local unit visionDummy = CreateUnit(GetOwningPlayer(caster), 'e02A', GetUnitX(target), GetUnitY(target), 0)

        call UnitAddPermanentAbility(stunDummy, 'A0PZ')
        call IssueTargetOrderById(stunDummy, 852095, target)
        call UnitApplyTimedLife(stunDummy, 'BTLF', 1)
        call UnitApplyTimedLife(visionDummy, 'BTLF', 1)

        set stunDummy = null
        set visionDummy = null
    endfunction

    private function OnRetractUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer segIdx = LoadInteger(HY, h, HY_KEY_SEG_COUNT)
        local boolean isDragging = LoadBoolean(HY, h, HY_KEY_IS_DRAGGING)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit segment = LoadUnitHandle(HY, h, HY_KEY_CHAIN_BASE + segIdx)
        local real x
        local real y

        if isDragging then
            set x = GetUnitX(segment)
            set y = GetUnitY(segment)
            if GetDistanceBetween(x, y, GetUnitX(target), GetUnitY(target)) < 1200 then
                if IsUnitType(target, UNIT_TYPE_HERO) then
                    call SaveBoolean(OtherHashTable, GetHandleId(target), 99, true)
                endif
                call SetUnitX(target, x)
                call SetUnitY(target, y)
                if ModuloInteger(GetTriggerEvalCount(trig), 3) == 0 and IsUnitEnemy(target, GetOwningPlayer(segment)) then
                    call FYX(target, .1)
                endif
            else
                call SaveBoolean(HY, h, HY_KEY_IS_DRAGGING, false)
            endif
            if target == null then
                call SaveBoolean(HY, h, HY_KEY_IS_DRAGGING, false)
            endif
        endif

        call RemoveUnit(segment)
        set segIdx = segIdx - 1
        call SaveInteger(HY, h, HY_KEY_SEG_COUNT, segIdx)
        if segIdx <= 0 then
            call UnitDecNoPathingCount(target)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set target = null
        set segment = null
        return false
    endfunction

    private function OnExtendUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer segCount = LoadInteger(HY, h, HY_KEY_SEG_COUNT)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local trigger retractTrig = LoadTriggerHandle(HY, h, HY_KEY_RETRACT_TRIG)
        local integer retractH = GetHandleId(retractTrig)
        local group g
        local unit target
        local real x
        local real y
        local integer playerH = GetHandleId(GetOwningPlayer(caster))
        local real radius = 110
        local real traveled = LoadReal(HY, h, HY_KEY_TRAVELED) + 40.
        local real distance = LoadReal(HY, h, HY_KEY_DISTANCE)

        call SaveReal(HY, h, HY_KEY_TRAVELED, traveled)
        if traveled < distance then
            set segCount = segCount + 1
            if segCount == 1 then
                set radius = 50
            elseif segCount == 2 then
                set radius = 75
            endif
            call SaveInteger(HY, h, HY_KEY_SEG_COUNT, segCount)
            set x = GetUnitX(caster) + segCount * 40 * Cos(angle * bj_DEGTORAD)
            set y = GetUnitY(caster) + segCount * 40 * Sin(angle * bj_DEGTORAD)
            call SaveUnitHandle(HY, retractH, HY_KEY_CHAIN_BASE + segCount, CreateUnit(GetOwningPlayer(caster), 'u00H', x, y, angle))

            set g = AllocationGroup(380)
            call GroupEnumUnitsInArea(g, x, y, radius, Condition(function D9X))
            call GroupRemoveUnit(g, caster)
            if GetUnitTypeId(caster) == 'e00E' then
                call GroupRemoveUnit(g, PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))])
            endif
            set target = GroupPickRandomUnit(g)
            call DeallocateGroup(g)

            if target != null then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call TriggerRegisterTimerEvent(retractTrig, .025, true)
                call TriggerRegisterDeathEvent(retractTrig, target)
                call TriggerAddCondition(retractTrig, Condition(function OnRetractUpdate))
                call SaveInteger(HY, retractH, HY_KEY_SEG_COUNT, segCount)
                call SaveBoolean(HY, retractH, HY_KEY_IS_DRAGGING, true)
                call SaveUnitHandle(HY, retractH, HY_KEY_TARGET, target)
                call UnitIncNoPathingCount(target)

                if IsUnitEnemy(target, GetOwningPlayer(caster)) then
                    if IsUnitType(target, UNIT_TYPE_HERO) then
                        call SaveInteger(OtherHashTable, playerH, 'HK_H', LoadInteger(OtherHashTable, playerH, 'HK_H') + 1)
                        call StoreDrCacheData("HA_Hits" + I2S(GetPlayerId(GetOwningPlayer(caster))), LoadInteger(OtherHashTable, playerH, 'HK_H'))
                        call StartTimedUnitFlag(caster, 4400, 1.5)
                    endif
                    call ApplyHookImpact(caster, target)
                    call UnitDamageTargetEx(caster, target, 7, 90 * level)
                    call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", target, "origin"))
                endif
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call TriggerRegisterTimerEvent(retractTrig, .025, true)
            call TriggerAddCondition(retractTrig, Condition(function OnRetractUpdate))
            call SaveInteger(HY, retractH, HY_KEY_SEG_COUNT, segCount)
            call SaveBoolean(HY, retractH, HY_KEY_IS_DRAGGING, false)
        endif

        set trig = null
        set caster = null
        set retractTrig = null
        set g = null
        set target = null
        return false
    endfunction

    function MeatHookOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetSpellTargetX(), GetSpellTargetY())
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer playerH = GetHandleId(GetOwningPlayer(caster))
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 900. + level * 100. + GetUnitCastRangeBonus(caster)

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_DISTANCE, distance)
        call SaveInteger(HY, h, HY_KEY_SEG_COUNT, 0)
        call SaveTriggerHandle(HY, h, HY_KEY_RETRACT_TRIG, CreateTrigger())
        call TriggerRegisterTimerEvent(trig, .025, true)
        call TriggerAddCondition(trig, Condition(function OnExtendUpdate))
        call SaveInteger(OtherHashTable, playerH, 'HK_T', LoadInteger(OtherHashTable, playerH, 'HK_T') + 1)
        call StoreDrCacheData("HA_Total" + I2S(GetPlayerId(GetOwningPlayer(caster))), LoadInteger(OtherHashTable, playerH, 'HK_T'))

        set caster = null
        set trig = null
    endfunction

endscope
