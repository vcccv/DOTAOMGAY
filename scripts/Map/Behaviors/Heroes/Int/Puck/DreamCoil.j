scope DreamCoil

    //***************************************************************************
    //*
    //*  梦境缠绕
    //*
    //***************************************************************************
    globals
        private integer CoilLevel
        private integer CoilVariant
        private real CoilInitialDamage
        private unit CoilCenterDummy

        private constant integer HY_KEY_COIL_DUMMY = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CENTER_X = 6
        private constant integer HY_KEY_CENTER_Y = 7
        private constant integer HY_KEY_PULL_TARGET = 17
        private constant integer HY_KEY_TETHER_TARGET = 30
        private constant integer HY_KEY_PULL_ANGLE = 137
        private constant integer HY_KEY_PULL_DISTANCE = 138
        private constant integer HY_KEY_VARIANT = 152
        private constant integer HY_KEY_LIGHTNING = 196
    endglobals

    private function ApplyScepterCoilBreakStun takes unit target, integer level returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddAbility(dummy, 'A42T')
        call SetUnitAbilityLevel(dummy, 'A42T', level)
        call IssueTargetOrderById(dummy, 852095, target)
        set dummy = null
    endfunction

    private function DreamCoilPullOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target
        local real nextX
        local real nextY
        local real dist
        local real angle

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set target = LoadUnitHandle(HY, h, HY_KEY_PULL_TARGET)
            set dist = LoadReal(HY, h, HY_KEY_PULL_DISTANCE)
            set angle = LoadReal(HY, h, HY_KEY_PULL_ANGLE)
            set nextX = GetUnitX(target) + dist / 15 * Cos(angle)
            set nextY = GetUnitY(target) + dist / 15 * Sin(angle)
            // 共享 OtherHashTable 键 99（位移标记）
            call SaveBoolean(OtherHashTable, GetHandleId(target), 99, true)
            call SetUnitPosition(target, nextX, nextY)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\FlakCannons\\FlakTarget.mdl", nextX, nextY))
            if GetTriggerEvalCount(t) > 15 then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        endif

        set t = null
        set target = null
        return false
    endfunction

    private function StartDreamCoilPull takes unit target, unit coilDummy returns nothing
        local trigger t
        local integer h

        if RFX(target) then
            return
        endif

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerRegisterTimerEvent(t, 0.025, true)
        call TriggerAddCondition(t, Condition(function DreamCoilPullOnTick))
        call SaveReal(HY, h, HY_KEY_CENTER_X, GetUnitX(coilDummy))
        call SaveReal(HY, h, HY_KEY_CENTER_Y, GetUnitY(coilDummy))
        call SaveReal(HY, h, HY_KEY_PULL_DISTANCE, GetDistanceBetween(GetUnitX(coilDummy), GetUnitY(coilDummy), GetUnitX(target), GetUnitY(target)))
        call SaveReal(HY, h, HY_KEY_PULL_ANGLE, Atan2(GetUnitY(coilDummy) - GetUnitY(target), GetUnitX(coilDummy) - GetUnitX(target)))
        call SaveUnitHandle(HY, h, HY_KEY_PULL_TARGET, target)

        set t = null
    endfunction

    private function OnDreamCoilBreak takes unit coilDummy, unit target, integer level, integer variant returns nothing
        if variant == 1 then
            call UnitDamageTargetEx(coilDummy, target, 1, level * 50 + 50)
            call CommonUnitAddStun(target, 0.75 + 0.75 * level, false)
        else
            call UnitDamageTargetEx(coilDummy, target, 1, level * 50 + 150)
            call ApplyScepterCoilBreakStun(target, level)
        endif
    endfunction

    private function ApplyDreamCoilInitialStun takes unit caster, unit target returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddPermanentAbility(dummy, 'A0SF')
        call IssueTargetOrderById(dummy, 852095, target)
        set dummy = null
    endfunction

    private function DreamCoilTetherOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer variant = LoadInteger(HY, h, HY_KEY_VARIANT)
        local unit coilDummy = LoadUnitHandle(HY, h, HY_KEY_COIL_DUMMY)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TETHER_TARGET)
        local lightning bolt = LoadLightningHandle(HY, h, HY_KEY_LIGHTNING)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if variant == 2 and GetTriggerUnit() == coilDummy then
                call StartDreamCoilPull(target, coilDummy)
            endif
            call DestroyLightning(bolt)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call MoveLightning(bolt, true, GetUnitX(coilDummy), GetUnitY(coilDummy), GetUnitX(target), GetUnitY(target))
            if GetDistanceBetween(GetUnitX(coilDummy), GetUnitY(coilDummy), GetUnitX(target), GetUnitY(target)) > 600 then
                call DestroyLightning(bolt)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call OnDreamCoilBreak(coilDummy, target, level, variant)
                if variant == 2 then
                    call StartDreamCoilPull(target, coilDummy)
                endif
            endif
        endif

        set t = null
        set coilDummy = null
        set target = null
        set bolt = null
        return false
    endfunction

    private function AttachDreamCoilToEnumUnit takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit target = GetEnumUnit()
        local lightning bolt = AddLightning("HWPB", true, GetUnitX(CoilCenterDummy), GetUnitY(CoilCenterDummy), GetUnitX(target), GetUnitY(target))

        call SetLightningColor(bolt, 0, 0.7, 1, 1)
        call SaveLightningHandle(HY, h, HY_KEY_LIGHTNING, bolt)
        call SaveUnitHandle(HY, h, HY_KEY_COIL_DUMMY, CoilCenterDummy)
        call SaveUnitHandle(HY, h, HY_KEY_TETHER_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, CoilLevel)
        call SaveInteger(HY, h, HY_KEY_VARIANT, CoilVariant)
        call TriggerRegisterTimerEvent(t, 0.03, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerRegisterDeathEvent(t, CoilCenterDummy)
        call TriggerAddCondition(t, Condition(function DreamCoilTetherOnTick))
        call UnitDamageTargetEx(GetTriggerUnit(), target, 1, CoilInitialDamage)
        call ApplyDreamCoilInitialStun(GetTriggerUnit(), target)

        set t = null
        set target = null
        set bolt = null
    endfunction

    private function DreamCoilTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitEnemy(TempUnit, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and (IsUnitIllusion(candidate) or IsUnitType(candidate, UNIT_TYPE_HERO))
        set candidate = null
        return ok
    endfunction

    function DreamCoilOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit coilDummy = CreateUnit(GetOwningPlayer(caster), 'e00U', x, y, 0)
        local group g = AllocationGroup(198)
        local integer level = GetUnitAbilityLevel(caster, 'A0S8')
        local real duration = 6
        local integer variant = 1

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A1QP')
            set duration = 8
            set variant = 2
        endif

        call SetUnitAnimation(coilDummy, "channel")
        call BUX(coilDummy, duration)
        set CoilCenterDummy = coilDummy
        set CoilInitialDamage = level * 50 + 50
        set CoilLevel = level
        set CoilVariant = variant
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 400, Condition(function DreamCoilTargetFilter))
        call ForGroup(g, function AttachDreamCoilToEnumUnit)
        call DeallocateGroup(g)

        set g = null
        set coilDummy = null
        set caster = null
    endfunction

endscope
