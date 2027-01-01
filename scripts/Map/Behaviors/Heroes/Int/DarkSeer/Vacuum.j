scope Vacuum

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CENTER_X = 6
        private constant integer HY_KEY_CENTER_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_PULL_ANGLE = 137
        private constant integer HY_KEY_PULL_DIST = 138

        private real enumCenterX
        private real enumCenterY
        private integer enumLevel
    endglobals

    private function OnPullUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local real centerX = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real centerY = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local integer level
        local unit caster
        local unit target
        local real nextX
        local real nextY
        local real dist
        local real angle
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetUnitPathing(LoadUnitHandle(HY, h, HY_KEY_TARGET), true)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
            set dist = LoadReal(HY, h, HY_KEY_PULL_DIST)
            set centerX = LoadReal(HY, h, HY_KEY_CENTER_X)
            set centerY = LoadReal(HY, h, HY_KEY_CENTER_Y)
            set angle = LoadReal(HY, h, HY_KEY_PULL_ANGLE)
            set nextX = GetUnitX(target) + dist / 15 * Cos(angle)
            set nextY = GetUnitY(target) + dist / 15 * Sin(angle)
            if IsUnitType(target, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(target), 99, true)
                call SetUnitPosition(target, nextX, nextY)
            else
                call SetUnitX(target, nextX)
                call SetUnitY(target, nextY)
            endif
            if GetTriggerEvalCount(trig) > 15 then
                set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
                set level = LoadInteger(HY, h, HY_KEY_LEVEL)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call SetUnitPathing(target, true)
                call UnitDamageTargetEx(caster, target, 1, level * 40)
                set caster = null
            endif
            set target = null
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnEnumPull takes nothing returns nothing
        local trigger trig = null
        local unit caster = null
        local unit target = GetEnumUnit()
        local integer h
        if RFX(target) then
            set target = null
            return
        endif
        set trig = CreateTrigger()
        set caster = GetTriggerUnit()
        set h = GetHandleId(trig)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterTimerEvent(trig, .025, true)
        call TriggerAddCondition(trig, Condition(function OnPullUpdate))
        call SaveReal(HY, h, HY_KEY_CENTER_X, enumCenterX * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, enumCenterY * 1.)
        call SaveReal(HY, h, HY_KEY_PULL_DIST, GetDistanceBetween(enumCenterX, enumCenterY, GetUnitX(target), GetUnitY(target)) * 1.)
        call SaveReal(HY, h, HY_KEY_PULL_ANGLE, Atan2(enumCenterY - GetUnitY(target), enumCenterX - GetUnitX(target)) * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, enumLevel)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SetUnitPathing(target, false)
        set trig = null
        set caster = null
        set target = null
    endfunction

    function VacuumOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(316)
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), 'A0QE')
        local real radius = 150 + 100 * level
        set TempUnit = GetTriggerUnit()
        call PlaySoundAtPosition(snd_DivineShieldDeath, x, y)
        call DestroyEffect(AddSpecialEffect("war3mapImported\\Star Aura.mdx", x, y))
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        set enumCenterX = x
        set enumCenterY = y
        set enumLevel = level
        call ForGroup(g, function OnEnumPull)
        call KillTreeByCircle(x, y, 200)
        call DeallocateGroup(g)
        set g = null
    endfunction

    function VacuumOnSpellCast takes nothing returns nothing
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        if A4X(x, y) == false or IsPointInRegion(TerrainCliffRegion, x * 1., y * 1.) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n03K'))
        endif
    endfunction

endscope
