scope StoneGaze

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_AMP_RATIO = 0
        private constant integer HY_KEY_DAMAGE_LOCK = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_TRACKED_GROUP = 187
        private constant integer HY_KEY_GAZE_TIME = 799

        private unit enumCaster = null
    endglobals

    private function OnEnumResetGazeTimer takes nothing returns nothing
        local unit target = GetEnumUnit()
        call SaveReal(HY, GetHandleId(target), HY_KEY_GAZE_TIME, .0)
        set target = null
    endfunction

    private function OnEnumRemoveGazeSlow takes nothing returns nothing
        local unit target = GetEnumUnit()
        call UnitRemoveAbility(target, 'A2S3')
        call UnitRemoveAbility(target, 'A2TM')
        call UnitRemoveAbility(target, 'B0BQ')
        call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target))
        set target = null
    endfunction

    private function OnPetrifiedDamaged takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real bonusRatio = LoadReal(HY, h, HY_KEY_AMP_RATIO)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if LoadBoolean(HY, h, HY_KEY_DAMAGE_LOCK) == false then
                call SaveBoolean(HY, h, HY_KEY_DAMAGE_LOCK, true)
                call UnitDamageTargetEx(GetEventDamageSource(), GetTriggerUnit(), 7, GetEventDamage() * bonusRatio)
                call SaveBoolean(HY, h, HY_KEY_DAMAGE_LOCK, false)
            endif
        else
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call UnitRemoveAbility(target, 'A2S1')
            call UnitRemoveAbility(target, 'A2TL')
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyPetrify takes unit caster, unit target, integer level returns nothing
        local trigger t
        local integer h
        local unit dummy
        local real bonusRatio

        if IsUnitIllusion(target) then
            call KillUnit(target)
            return
        endif
        set t = CreateTrigger()
        set h = GetHandleId(t)
        set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddAbility(dummy, 'A2S4')
        call IssueTargetOrderById(dummy, 852095, target)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(t, 3, false)
        call TriggerAddCondition(t, Condition(function OnPetrifiedDamaged))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Abilities\\Spells\\Orc\\EtherealForm\\SpiritWalkerChange.mdl", target, "chest"))
        set bonusRatio = .2 + .1 * level
        call SaveReal(HY, h, HY_KEY_AMP_RATIO, bonusRatio)
        call UnitAddPermanentAbility(target, 'A2S1')
        call UnitAddPermanentAbility(target, 'A2TL')
        call SetPlayerAbilityAvailable(GetOwningPlayer(target), 'A2S1', false)

        set t = null
        set dummy = null
    endfunction

    private function OnEnumUpdateGaze takes nothing returns nothing
        local unit target = GetEnumUnit()

        call SaveReal(HY, GetHandleId(target), HY_KEY_GAZE_TIME, (LoadReal(HY, GetHandleId(target), HY_KEY_GAZE_TIME) + .02) * 1.)
        if GetUnitAbilityLevel(target, 'A2S3') == 0 then
            call UnitAddPermanentAbility(target, 'A2S3')
            call UnitAddPermanentAbility(target, 'A2TM')
            call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target) * .5)
        endif
        if LoadReal(HY, GetHandleId(target), HY_KEY_GAZE_TIME) == 2. then
            call ApplyPetrify(enumCaster, target, Q2)
        endif

        set target = null
    endfunction

    private function IsFacingCaster takes unit caster, unit target returns boolean
        local real angleToCaster = AngleBetweenUnit(target, caster)
        local real targetFacing = GetUnitFacing(target)
        local real leftMin
        local real leftMax
        local real wrapLeftMin = -1.
        local real wrapLeftMax = -1.
        local real rightMin
        local real rightMax
        local real wrapRightMin = -1.
        local real wrapRightMax = -1.

        set leftMin = RMaxBJ(targetFacing - 85, 0)
        set leftMax = targetFacing
        if targetFacing - 85 <= 0 then
            set wrapLeftMin = 360 - (85 - (leftMax - leftMin))
            set wrapLeftMax = 360
        endif
        set rightMin = targetFacing
        set rightMax = RMinBJ(targetFacing + 85, 360)
        if targetFacing + 85 >= 360 then
            set wrapRightMin = 0
            set wrapRightMax = 0 + (85 - (rightMax - rightMin))
        endif
        if angleToCaster < 0 then
            set angleToCaster = angleToCaster + 360
        elseif angleToCaster > 360 then
            set angleToCaster = angleToCaster - 360
        endif
        if (angleToCaster > leftMin and angleToCaster < leftMax) or (wrapLeftMin != -1 and angleToCaster > wrapLeftMin and angleToCaster < wrapLeftMax) or (angleToCaster > rightMin and angleToCaster < rightMax) or (wrapRightMin != -1 and angleToCaster > wrapRightMin and angleToCaster < wrapRightMax) then
            return true
        endif
        return false
    endfunction

    private function IsValidGazeTarget takes nothing returns boolean
        return FilterLivingEnemyNonStructureNonWard() and IsFacingCaster(TempUnit, GetFilterUnit())
    endfunction

    private function OnStoneGazeTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group facingGroup = AllocationGroup(362)
        local group diffGroup = AllocationGroup(363)
        local group trackedGroup = LoadGroupHandle(HY, h, HY_KEY_TRACKED_GROUP)

        set enumCaster = caster
        set TempUnit = caster
        set Q2 = level
        call GroupEnumUnitsInArea(facingGroup, GetUnitX(caster), GetUnitY(caster), 1000, Condition(function IsValidGazeTarget))
        call ForGroup(facingGroup, function OnEnumUpdateGaze)
        call GroupAddGroup(facingGroup, trackedGroup)
        call GroupAddGroup(trackedGroup, diffGroup)
        call GroupRemoveGroup(facingGroup, diffGroup)
        call DeallocateGroup(facingGroup)
        call DeallocateGroup(diffGroup)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
        if GetTriggerEvalCount(t) > R2I(6 / .02) then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call ForGroup(trackedGroup, function OnEnumRemoveGazeSlow)
            call ForGroup(trackedGroup, function OnEnumResetGazeTimer)
            call DeallocateGroup(trackedGroup)
        else
            call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Abilities\\Spells\\Orc\\EtherealForm\\SpiritWalkerChange.mdl", caster, "chest"))
        endif

        set enumCaster = null
        set caster = null
        set facingGroup = null
        set diffGroup = null
        set trackedGroup = null
        set t = null
        return false
    endfunction

    function StoneGazeOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, .02, true)
        call TriggerRegisterTimerEvent(t, .0, false)
        call TriggerAddCondition(t, Condition(function OnStoneGazeTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()))
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Abilities\\Spells\\Orc\\EtherealForm\\SpiritWalkerChange.mdl", GetTriggerUnit(), "chest"))
        call SaveGroupHandle(HY, h, HY_KEY_TRACKED_GROUP, AllocationGroup(364))

        set t = null
    endfunction

endscope
