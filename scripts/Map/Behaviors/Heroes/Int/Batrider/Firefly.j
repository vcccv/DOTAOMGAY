scope Firefly

    globals
        private unit enumCaster = null
        private integer enumDamage = 0

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_PATHING_X = 6
        private constant integer HY_KEY_PATHING_Y = 7
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24
        private constant integer HY_KEY_TRAIL_COUNT = 34
        private constant integer HY_KEY_TRAIL_X_BASE = 2300
        private constant integer HY_KEY_TRAIL_Y_BASE = 2500
        private constant integer HY_KEY_TRAIL_EFFECT_BASE = 2700
    endglobals

    private function AggroNeutralEnum takes nothing returns nothing
        local unit caster = enumCaster
        local unit neutral = GetEnumUnit()
        local unit candidate
        local group g
        if GetUnitCurrentOrder(neutral) == 0 then
            set g = AllocationGroup(307)
            set TempUnit = neutral
            call GroupEnumUnitsInArea(g, GetUnitX(neutral), GetUnitY(neutral), 825, Condition(function DKX))
            set candidate = FirstOfGroup(g)
            if candidate != null then
                call GroupRemoveUnit(g, candidate)
            endif
            if FirstOfGroup(g) == null and candidate == caster then
                call IssueTargetOrderById(neutral, 851983, candidate)
            endif
            call DeallocateGroup(g)
            set candidate = null
            set g = null
        endif
        set caster = null
        set neutral = null
    endfunction

    private function AggroNearbyNeutrals takes unit caster returns nothing
        local group g = AllocationGroup(308)
        set TempUnit = caster
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 1000, Condition(function FRX))
        call ForGroup(g, function AggroNeutralEnum)
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function DamageEnum takes nothing returns nothing
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumDamage)
    endfunction

    private function DamageTrailArea takes unit caster, integer h, integer count, integer level returns nothing
        local group combined = AllocationGroup(309)
        local group segment = AllocationGroup(310)
        local integer i = 0
        set TempUnit = caster
        loop
        exitwhen i > count
            call GroupEnumUnitsInArea(segment, LoadReal(HY, h, HY_KEY_TRAIL_X_BASE + i), LoadReal(HY, h, HY_KEY_TRAIL_Y_BASE + i), 200, Condition(function DKX))
            call GroupAddGroup(segment, combined)
            call GroupClear(segment)
            set i = i + 1
        endloop
        call DeallocateGroup(segment)
        if FirstOfGroup(combined) != null then
            set enumCaster = caster
            set enumDamage = level * 10 - 5
            call ForGroup(combined, function DamageEnum)
        endif
        call DeallocateGroup(combined)
        set combined = null
        set segment = null
    endfunction

    private function OnTrailTick takes nothing returns boolean
        local unit caster = null
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer count = LoadInteger(HY, h, HY_KEY_TRAIL_COUNT)
        local integer i
        local real x
        local real y
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetTriggerEvalCount(t) > 360 then
            set i = 0
            loop
            exitwhen i > count
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TRAIL_EFFECT_BASE + i))
                set i = i + 1
            endloop
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            set t = null
            return false
        endif
        set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        set x = GetWidgetX(caster)
        set y = GetWidgetY(caster)
        if GameHasObservers then
            call AggroNearbyNeutrals(caster)
        endif
        if GetDistanceBetween(x, y, LoadReal(HY, h, HY_KEY_LAST_X), LoadReal(HY, h, HY_KEY_LAST_Y)) > 125 then
            set count = count + 1
            call SaveInteger(HY, h, HY_KEY_TRAIL_COUNT, count)
            call SaveReal(HY, h, HY_KEY_LAST_X, x * 1.)
            call SaveReal(HY, h, HY_KEY_LAST_Y, y * 1.)
            call SaveEffectHandle(HY, h, HY_KEY_TRAIL_EFFECT_BASE + count, AddSpecialEffect("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", x, y))
            call SaveReal(HY, h, HY_KEY_TRAIL_X_BASE + count, x * 1.)
            call SaveReal(HY, h, HY_KEY_TRAIL_Y_BASE + count, y * 1.)
        endif
        if ModuloInteger(GetTriggerEvalCount(t), 10) == 0 then
            set BatriderFireflyDamaging = true
            call DamageTrailArea(caster, h, count, level)
            set BatriderFireflyDamaging = false
        endif
        if IsUnitDeath(caster) == false then
            call KillTreeByCircle(x, y, 100)
        endif
        set caster = null
        set t = null
        return false
    endfunction

    private function StartTrail takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local real x = GetWidgetX(caster)
        local real y = GetWidgetY(caster)
        call TriggerRegisterTimerEvent(t, .05, true)
        call TriggerAddCondition(t, Condition(function OnTrailTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveEffectHandle(HY, h, HY_KEY_TRAIL_EFFECT_BASE, AddSpecialEffect("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", x, y))
        call SaveReal(HY, h, HY_KEY_LAST_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, y * 1.)
        call SaveReal(HY, h, HY_KEY_TRAIL_X_BASE, x * 1.)
        call SaveReal(HY, h, HY_KEY_TRAIL_Y_BASE, y * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        set caster = null
        set t = null
    endfunction

    private function RestorePathing takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local real x = LoadReal(HY, h, HY_KEY_PATHING_X)
        local real y = LoadReal(HY, h, HY_KEY_PATHING_Y)
        call SetTerrainPathable(x, y, PATHING_TYPE_WALKABILITY, false)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        set t = null
        return false
    endfunction

    private function UnlockLandingPathing takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        call SetTerrainPathable(x, y, PATHING_TYPE_WALKABILITY, true)
        call TriggerRegisterTimerEvent(t, 0, false)
        call TriggerAddCondition(t, Condition(function RestorePathing))
        call SaveReal(HY, h, HY_KEY_PATHING_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_PATHING_Y, y * 1.)
        set caster = null
        set t = null
    endfunction

    function FireflyOnSpellEffect takes nothing returns nothing
        if GetUnitTypeId(GetTriggerUnit()) != 'O017' then
            call StartTrail()
            if GetRandomInt(1, 10) == 1 then
                call PlaySoundOnUnitBJ(snd_Firefly, 100, GetTriggerUnit())
            endif
        elseif IsTerrainPathable(GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), PATHING_TYPE_WALKABILITY) then
            call UnlockLandingPathing()
        endif
    endfunction

endscope
