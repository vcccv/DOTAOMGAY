scope Trample

    globals
        private unit enumCaster = null
        private group enumHitGroup = null
        private real enumDamage = 0.

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_ANGLE = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_TARGET_X = 1
        private constant integer HY_KEY_TARGET_Y = 2
        private constant integer HY_KEY_HIT_GROUP = 2
        private constant integer HY_KEY_STEP = 3
        private constant integer HY_KEY_EFFECT_1 = 4
        private constant integer HY_KEY_EFFECT_2 = 5
    endglobals

    private function TargetFilter takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumCaster)) and IsAliveNotStrucNotWard(GetFilterUnit()) and IsUnitType(GetFilterUnit(), UNIT_TYPE_MECHANICAL) == false and IsUnitInGroup(GetFilterUnit(), enumHitGroup) == false
    endfunction

    private function HitEnum takes nothing returns nothing
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumDamage)
        call UnitAddAbilityToTimed(GetEnumUnit(), 'A3LA', 1, 3., 'A32c')
        call GroupAddUnit(enumHitGroup, GetEnumUnit())
    endfunction

    private function OnDashTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real targetX = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real targetY = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real cx
        local real cy
        local real step = LoadReal(HY, h, HY_KEY_STEP)
        local group g = null
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetUnitPathing(caster, true)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_1))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_2))
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call SetUnitPosition(caster, CoordinateX50(GetUnitX(caster) + step * Cos(angle)), CoordinateY50(GetUnitY(caster) + step * Sin(angle)))
            if ModuloInteger(GetTriggerEvalCount(t), 10) == 0 then
                call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 150)
            endif
            call SetUnitFacing(caster, angle * bj_RADTODEG)
            if GetDistanceBetween(targetX, targetY, GetUnitX(caster), GetUnitY(caster)) < 50 or GetDistanceBetween(targetX, targetY, GetUnitX(caster), GetUnitY(caster)) > 1200 or GetTriggerEvalCount(t) > 1200. / step then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_1))
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT_2))
                call SetUnitPathing(caster, true)
                call SetUnitPosition(caster, CoordinateX50(GetUnitX(caster)), CoordinateY50(GetUnitY(caster)))
                call DeallocateGroup(hitGroup)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                call SetUnitAnimationByIndex(caster, LoadInteger(ObjectHashTable, GetUnitTypeId(caster), 'A1P8'))
                set cx = GetUnitX(caster)
                set cy = GetUnitY(caster)
                set g = AllocationGroup(118)
                set enumCaster = caster
                set enumHitGroup = hitGroup
                call GroupEnumUnitsInArea(g, cx, cy, 250, Condition(function TargetFilter))
                set enumDamage = 50. + level * 50.
                call ForGroup(g, function HitEnum)
                call GroupAddGroup(g, hitGroup)
                call DeallocateGroup(g)
            endif
        endif
        set g = null
        set hitGroup = null
        set caster = null
        set t = null
        return false
    endfunction

    function TrampleOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real cx = GetUnitX(caster)
        local real cy = GetUnitY(caster)
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real angle = AngleBetweenXY(cx, cy, x, y) * bj_DEGTORAD
        local trigger t
        local integer h
        local group hitGroup = AllocationGroup(119)
        local string attach1 = GetHeroFootAttachPointName(caster)
        local string attach2 = ""
        if attach1 == "foot" then
            set attach1 = "foot,right"
            set attach2 = "foot,left"
        endif
        if GetDistanceBetween(cx, cy, x, y) > 1000 then
            set x = cx + 1000 * Cos(angle)
            set y = cy + 1000 * Sin(angle)
        endif
        call SetUnitFacingTimed(caster, angle * bj_RADTODEG, .3)
        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, .02, true)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function OnDashTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT_1, AddSpecialEffectTarget("effects\\SandWaveMissile.mdx", caster, attach1))
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT_2, AddSpecialEffectTarget("effects\\SandWaveMissile.mdx", caster, attach2))
        call SaveReal(HY, h, HY_KEY_ANGLE, angle)
        call SaveReal(HY, h, HY_KEY_TARGET_X, x)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, y)
        call SaveReal(HY, h, HY_KEY_STEP, 1000. * .02)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, hitGroup)
        call SetUnitPathing(caster, false)
        set t = null
        set caster = null
        set hitGroup = null
    endfunction

endscope
