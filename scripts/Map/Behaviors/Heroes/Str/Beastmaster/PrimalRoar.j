
scope PrimalRoar

    globals
        constant integer SKILL_INDEX_PRIMAL_ROAR = GetHeroSKillIndexBySlot(HERO_INDEX_BEAST_MASTER, 4)

        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_ANGLE_DEG = 13
        private constant integer HY_KEY_PUSH_GROUP = 22
    endglobals

    private function OnPushSideways takes nothing returns nothing
        local unit target = GetEnumUnit()
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real angleDeg = bj_RADTODEG * Atan2(y - TempReal2, x - TempReal1)
        local real nx
        local real ny
        local real sideOffset
        if Sin((angleDeg - TempReal3) * bj_DEGTORAD) < 0 then
            set sideOffset = -90
        else
            set sideOffset = 90
        endif
        set nx = x + 15 * Cos((TempReal3 + sideOffset) * bj_DEGTORAD)
        set ny = y + 15 * Sin((TempReal3 + sideOffset) * bj_DEGTORAD)
        call SetUnitPosition(target, nx, ny)
        call SetUnitFacingTimed(target, TempReal3 - sideOffset, .3)
        if IsUnitType(target, UNIT_TYPE_HERO) then
            call SaveBoolean(OtherHashTable, GetHandleId(target), 99, true)
        endif
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", target, "origin"))
        set target = null
    endfunction

    private function OnPushTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local real angleDeg = LoadReal(HY, h, HY_KEY_ANGLE_DEG)
        local real x = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real y = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local group g = LoadGroupHandle(HY, h, HY_KEY_PUSH_GROUP)
        if GetTriggerEvalCount(trig) > 20 then
            call DeallocateGroup(g)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set TempReal1 = x
            set TempReal2 = y
            set TempReal3 = angleDeg
            call ForGroup(g, function OnPushSideways)
        endif
        set trig = null
        set g = null
        return false
    endfunction

    private function OnDamageEnum takes nothing returns nothing
        call UnitDamageTargetEx(TempUnit, GetEnumUnit(), 1, TempReal1)
    endfunction

    private function ApplyPrimalRoar takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0O2')
        local unit dummy
        local real angleDeg = bj_RADTODEG * Atan2(GetUnitY(target) - GetUnitY(caster), GetUnitX(target) - GetUnitX(caster))
        local real x
        local real y
        local group pushGroup = AllocationGroup(132)
        local group tmpGroup = AllocationGroup(133)
        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A289')
        endif
        call SaveGroupHandle(HY, h, HY_KEY_PUSH_GROUP, pushGroup)
        call SaveReal(HY, h, HY_KEY_ANGLE_DEG, angleDeg * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, GetUnitX(caster))
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, GetUnitY(caster))
        call TriggerRegisterTimerEvent(trig, .025, true)
        call TriggerAddCondition(trig, Condition(function OnPushTick))
        set x = GetUnitX(caster) + 50 * Cos(angleDeg * bj_DEGTORAD)
        set y = GetUnitY(caster) + 50 * Sin(angleDeg * bj_DEGTORAD)
        call GroupEnumUnitsInArea(tmpGroup, x, y, 250, Condition(function DDX))
        call GroupAddGroup(tmpGroup, pushGroup)
        call GroupClear(tmpGroup)
        set dummy = CreateUnit(GetOwningPlayer(caster), 'o00Y', x, y, angleDeg)
        call UnitApplyTimedLife(dummy, 'BTLF', 1)
        call UnitAddPermanentAbility(dummy, 'A0NY')
        call SetUnitAbilityLevel(dummy, 'A0NY', level)
        call IssueImmediateOrderById(dummy, 852096)
        set x = GetUnitX(caster) + 250 * Cos(angleDeg * bj_DEGTORAD)
        set y = GetUnitY(caster) + 250 * Sin(angleDeg * bj_DEGTORAD)
        call GroupEnumUnitsInArea(tmpGroup, x, y, 250, Condition(function DDX))
        call GroupAddGroup(tmpGroup, pushGroup)
        call GroupClear(tmpGroup)
        set dummy = CreateUnit(GetOwningPlayer(caster), 'o00Y', x, y, angleDeg)
        call UnitApplyTimedLife(dummy, 'BTLF', 1)
        call UnitAddPermanentAbility(dummy, 'A0NY')
        call SetUnitAbilityLevel(dummy, 'A0NY', level)
        call IssueImmediateOrderById(dummy, 852096)
        set x = GetUnitX(caster) + 450 * Cos(angleDeg * bj_DEGTORAD)
        set y = GetUnitY(caster) + 450 * Sin(angleDeg * bj_DEGTORAD)
        call GroupEnumUnitsInArea(tmpGroup, x, y, 250, Condition(function DDX))
        call GroupAddGroup(tmpGroup, pushGroup)
        call GroupClear(tmpGroup)
        set dummy = CreateUnit(GetOwningPlayer(caster), 'o00Y', x, y, angleDeg)
        call UnitApplyTimedLife(dummy, 'BTLF', 1)
        call UnitAddPermanentAbility(dummy, 'A0NY')
        call SetUnitAbilityLevel(dummy, 'A0NY', level)
        call IssueImmediateOrderById(dummy, 852096)
        if GetUnitAbilityLevel(caster, 'A0O2') == 0 then
            set x = GetUnitX(caster) + 650 * Cos(angleDeg * bj_DEGTORAD)
            set y = GetUnitY(caster) + 650 * Sin(angleDeg * bj_DEGTORAD)
            call GroupEnumUnitsInArea(tmpGroup, x, y, 250, Condition(function DDX))
            call GroupAddGroup(tmpGroup, pushGroup)
            call GroupClear(tmpGroup)
            set dummy = CreateUnit(GetOwningPlayer(caster), 'o00Y', x, y, angleDeg)
            call UnitApplyTimedLife(dummy, 'BTLF', 1)
            call UnitAddPermanentAbility(dummy, 'A0NY')
            call SetUnitAbilityLevel(dummy, 'A0NY', level)
            call IssueImmediateOrderById(dummy, 852096)
        endif
        call DeallocateGroup(tmpGroup)
        call GroupRemoveUnit(pushGroup, target)
        set TempReal1 = 150 + 50 * level
        set TempUnit = caster
        call ForGroup(pushGroup, function OnDamageEnum)
        set trig = null
        set caster = null
        set target = null
        set dummy = null
        set pushGroup = null
        set tmpGroup = null
    endfunction

    // 原始咆哮
    function PrimalRoarOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyPrimalRoar()
        endif
    endfunction

endscope
