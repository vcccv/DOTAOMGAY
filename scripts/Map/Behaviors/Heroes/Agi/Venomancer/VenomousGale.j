scope VenomousGale

    globals
        constant integer SKILL_INDEX_VENOMOUS_GALE = GetHeroSKillIndexBySlot(HERO_INDEX_VENOMANCER, 1)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_HIT_GROUP = 22
        private constant integer HY_KEY_MAX_TICKS = 101

        private integer s_level = 0
    endglobals

    private function OnEnumTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        local unit dummy
        if IsUnitInGroup(target, DK) == false then
            set dummy = CreateUnit(GetOwningPlayer(TempUnit), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddPermanentAbility(dummy, 'A17N')
            call SetUnitAbilityLevel(dummy, 'A17N', s_level)
            if IssueTargetOrderById(dummy, 852527, target) == false then
                call UnitShareVision(target, GetOwningPlayer(TempUnit), true)
                call IssueTargetOrderById(dummy, 852527, target)
                call UnitShareVision(target, GetOwningPlayer(TempUnit), false)
            endif
            call GroupAddUnit(DK, target)
            set dummy = null
        endif
        set target = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local group enumGroup
        local real x
        local real y
        local real nextX
        local real nextY
        local real stepDist = 30
        set s_level = level
        if GetTriggerEvalCount(trig) > LoadInteger(HY, h, HY_KEY_MAX_TICKS) then
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call ShowUnit(dummy, false)
            call KillUnit(dummy)
        else
            set x = GetUnitX(dummy)
            set y = GetUnitY(dummy)
            set enumGroup = AllocationGroup(405)
            set DK = hitGroup
            set TempUnit = dummy
            set TempReal1 = level * 70
            call GroupEnumUnitsInArea(enumGroup, x, y, 125, Condition(function DUX))
            call ForGroup(enumGroup, function OnEnumTarget)
            call DeallocateGroup(enumGroup)
            set nextX = CoordinateX50(x + stepDist * Cos(angle * bj_DEGTORAD))
            set nextY = CoordinateY50(y + stepDist * Sin(angle * bj_DEGTORAD))
            call SetUnitX(dummy, nextX)
            call SetUnitY(dummy, nextY)
        endif
        set trig = null
        set hitGroup = null
        set enumGroup = null
        set dummy = null
        return false
    endfunction

    function VenomousGaleOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local group hitGroup = AllocationGroup(406)
        local unit caster = GetTriggerUnit()
        local real x1 = GetUnitX(caster)
        local real y1 = GetUnitY(caster)
        local real x2 = GetSpellTargetX()
        local real y2 = GetSpellTargetY()
        local real angle = AngleBetweenXY(x1, y1, x2, y2)
        local integer level = GetUnitAbilityLevel(caster, 'A173')
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'h07K', x1, y1, angle)
        local real range = 840. + GetUnitCastRangeBonus(caster)
        call PlaySoundAtPosition(snd_VenomousGale, x1, y1)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, R2I(range / 30.))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, hitGroup)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(trig, .025, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        set trig = null
        set dummy = null
        set hitGroup = null
        set caster = null
    endfunction

endscope
