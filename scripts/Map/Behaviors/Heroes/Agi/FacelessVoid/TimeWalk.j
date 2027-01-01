scope TimeWalk

    globals
        private constant integer HY_KEY_MAX_STEPS = 0
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_CUR_X = 23
        private constant integer HY_KEY_CUR_Y = 24
        private constant integer HY_KEY_TARGET_X = 66
        private constant integer HY_KEY_TARGET_Y = 67
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_HIT_GROUP = 187

        private group s_hitGroup = null
        private integer s_slowAbilityId = 0
    endglobals

    private function OnEnumTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        if not IsUnitInGroup(target, s_hitGroup) then
            call GroupAddUnit(s_hitGroup, target)
            call UnitAddAbilityToTimed(target, s_slowAbilityId, 1, 3., 'B05Q')
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\SpellShieldAmulet\\SpellShieldCaster.mdl", target, "overhead"))
        endif
        set target = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real targetX = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real targetY = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer count = GetTriggerEvalCount(trig)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real curX = LoadReal(HY, h, HY_KEY_CUR_X)
        local real curY = LoadReal(HY, h, HY_KEY_CUR_Y)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local group enumGroup = AllocationGroup(327)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetDistanceBetween(x, y, targetX, targetY) <= 53 then
            set x = targetX
            set y = targetY
        else
            set x = curX + 60 * Cos(angle * bj_DEGTORAD)
            set y = curY + 60 * Sin(angle * bj_DEGTORAD)
        endif
        set x = CoordinateX50(x)
        set y = CoordinateY50(y)
        if level == 1 then
            set s_slowAbilityId = 'A294'
        elseif level == 2 then
            set s_slowAbilityId = 'A295'
        elseif level == 3 then
            set s_slowAbilityId = 'A296'
        elseif level == 4 then
            set s_slowAbilityId = 'A297'
        endif
        set TempUnit = caster
        set s_hitGroup = hitGroup
        call GroupEnumUnitsInArea(enumGroup, x, y, 300, Condition(function FilterLivingEnemyNotMagicImmune))
        call ForGroup(enumGroup, function OnEnumTarget)
        call DeallocateGroup(enumGroup)
        call SaveReal(HY, h, HY_KEY_CUR_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, y * 1.)
        call SetUnitPosition(caster, x, y)
        if (x == targetX and y == targetY) or count > LoadInteger(HY, h, HY_KEY_MAX_STEPS) then
            call SetUnitX(dummy, CoordinateX50(x))
            call SetUnitY(dummy, CoordinateY50(y))
            call IssueImmediateOrderById(dummy, 852096)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call SetUnitAnimation(caster, "stand")

            call ResetUnitVertexColor(caster)
            call UnitDecNoPathingCount(caster)
            call UnitDecInvulnerableCount(caster)

            // 4261 为全局共享时间漫游位移状态键
            call SaveInteger(HY, GetHandleId(caster), 4261, 2)
        endif
        set trig = null
        set caster = null
        set dummy = null
        set hitGroup = null
        set enumGroup = null
        return false
    endfunction

    function TimeWalkOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real x1 = GetUnitX(caster)
        local real y1 = GetUnitY(caster)
        local real x2
        local real y2
        local real angle
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x1, y1, 0)
        local real distance = 500 + 200 * GetUnitAbilityLevel(caster, 'A0LK') + GetUnitCastRangeBonus(caster)
        if GetSpellTargetUnit() == null then
            set x2 = GetSpellTargetX()
            set y2 = GetSpellTargetY()
        else
            set x2 = GetUnitX(GetSpellTargetUnit())
            set y2 = GetUnitY(GetSpellTargetUnit())
        endif
        set angle = AngleBetweenXY(x1, y1, x2, y2)
        call SetUnitAnimationByIndex(caster, 0)

        call SetUnitVertexColorEx(caster, 0, 0, 0, -1)
        call UnitIncNoPathingCount(caster)
        call UnitIncInvulnerableCount(caster)

        // 4261 为全局共享时间漫游位移状态键
        call SaveInteger(HY, GetHandleId(caster), 4261, 1)
        call SaveReal(HY, h, HY_KEY_TARGET_X, x2 * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, y2 * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_X, x1 * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, y1 * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(328))
        call SaveInteger(HY, h, HY_KEY_MAX_STEPS, R2I(distance / 60.))
        call UnitAddPermanentAbility(dummy, 'A0LA')
        call SetUnitAbilityLevel(dummy, 'A0LA', GetUnitAbilityLevel(caster, 'A0LK'))
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        set caster = null
        set trig = null
        set dummy = null
    endfunction

endscope
