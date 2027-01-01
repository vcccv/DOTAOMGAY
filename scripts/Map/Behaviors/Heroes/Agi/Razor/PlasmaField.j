scope PlasmaField

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_EFFECT = 32
        private constant integer HY_KEY_HIT_GROUP = 133

        private group s_hitGroup = null
        private integer s_level = 0
        private unit s_caster = null
        private real s_radius = 0.
    endglobals

    private function DamageTarget takes unit caster, unit target returns nothing
        local real minDamage = 10. + 20. * s_level
        local real maxDamage = 45. + 35. * s_level
        local real ratio = RMaxBJ(0., RMinBJ(1., s_radius / 700.))
        local real damage = minDamage + (maxDamage - minDamage) * ratio
        call UnitDamageTargetEx(caster, target, 1, damage)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\ChimaeraLightningMissile\\ChimaeraLightningMissile.mdl", target, "chest"))
    endfunction

    private function OnEnumTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        local group hitGroup = s_hitGroup
        local unit caster = s_caster
        if IsUnitInGroup(target, hitGroup) == false then
            call GroupAddUnit(hitGroup, target)
            call DamageTarget(caster, target)
        endif
        set target = null
        set hitGroup = null
        set caster = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local integer count = GetTriggerEvalCount(trig)
        local real x
        local real x0 = GetUnitX(caster)
        local real y
        local real y0 = GetUnitY(caster)
        local integer i
        local integer radius
        local group enumGroup = AllocationGroup(381)
        call SetUnitX(dummy, x0)
        call SetUnitY(dummy, y0)
        set s_hitGroup = hitGroup
        set s_caster = caster
        set s_level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if count > 20 then
            set radius = (41 - count) * 36
        else
            set radius = count * 36
        endif
        set s_radius = radius
        set i = 0
        loop
            exitwhen i > 36
            set x = x0 + radius * Cos(360 * i / 36 * bj_DEGTORAD)
            set y = y0 + radius * Sin(360 * i / 36 * bj_DEGTORAD)
            set TempUnit = caster
            call GroupEnumUnitsInArea(enumGroup, x, y, 100, Condition(function DUX))
            call ForGroup(enumGroup, function OnEnumTarget)
            set i = i + 1
        endloop
        call DeallocateGroup(enumGroup)
        if count == 40 then
            call KillUnit(dummy)
            call DeallocateGroup(hitGroup)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif count == 20 then
            call GroupClear(hitGroup)
        endif
        set trig = null
        set dummy = null
        set hitGroup = null
        set caster = null
        set enumGroup = null
        return false
    endfunction

    function PlasmaFieldOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit dummy
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set dummy = CreateUnit(GetOwningPlayer(caster), 'h092', x, y, 0)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("effects\\Lightning_Ball_Tail_FX.mdx", caster, "origin"))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(382))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call TriggerRegisterTimerEvent(trig, .06, true)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        set trig = null
        set dummy = null
        set caster = null
    endfunction

endscope
