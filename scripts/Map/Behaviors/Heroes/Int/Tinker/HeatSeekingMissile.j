scope HeatSeekingMissile

    globals
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    private function TargetFilter takes nothing returns boolean
        return (IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) or IsUnitIllusion(GetFilterUnit())) and IsUnitMagicImmune(GetFilterUnit()) == false and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit)) and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
    endfunction

    function HeatSeekingMissileOnMissileHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        call UnitDamageTargetEx(caster, target, 1, 50 + 75 * level)
        set caster = null
        set target = null
    endfunction

    private function FindClosestTarget takes unit caster, group candidates returns unit
        local real minDistance = 99999
        local real dist = 0
        local unit closest = null
        local unit candidate = null
        local group copy = AllocationGroup(281)
        call GroupAddGroup(candidates, copy)
        loop
            set candidate = FirstOfGroup(copy)
        exitwhen candidate == null
            call GroupRemoveUnit(copy, candidate)
            set dist = GetUnitDistanceEx(caster, candidate)
            if dist < minDistance then
                set minDistance = dist
                set closest = candidate
            endif
        endloop
        call DeallocateGroup(copy)
        set copy = null
        set candidate = null
        set TempUnit = closest
        set closest = null
        return TempUnit
    endfunction

    function HeatSeekingMissileOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = null
        local trigger t = null
        local group g = AllocationGroup(282)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local integer maxTargets = 4
        local integer count = 0
        if GetSpellAbilityId() == 'A05E' then
            set maxTargets = 2
        endif
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 2500, Condition(function TargetFilter))
        if CountUnitsInGroup(g) > 0 then
            loop
                set target = FindClosestTarget(caster, g)
                if target != null then
                    call GroupRemoveUnit(g, target)
                    set t = LaunchMissileDummyById(caster, target, 'hTKR', "HeatSeekingMissileOnMissileHit", 900, true, true)
                    call SaveInteger(HY, GetHandleId(t), HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
                    set count = count + 1
                endif
            exitwhen count >= maxTargets or target == null
            endloop
        endif
        call DeallocateGroup(g)
        set g = null
        set caster = null
        set target = null
        set t = null
    endfunction

endscope
