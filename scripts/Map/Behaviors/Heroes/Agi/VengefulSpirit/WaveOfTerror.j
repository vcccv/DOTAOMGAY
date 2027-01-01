scope WaveOfTerror

    globals
        private constant integer HY_KEY_DISTANCE = 0
        private constant integer HY_KEY_MAX_DISTANCE = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_HIT_GROUP = 133
    endglobals

    private function ApplyArmorDebuff takes unit dummy, real x, real y, integer level returns nothing
        call SetUnitPosition(dummy, x, y)
        call IssueImmediateOrderById(dummy, 852588)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Other\\HowlOfTerror\\HowlCaster.mdl", x, y))
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group enumGroup
        local real distance = LoadReal(HY, h, HY_KEY_DISTANCE)
        local real maxDistance = LoadReal(HY, h, HY_KEY_MAX_DISTANCE)
        local player casterPlayer = GetOwningPlayer(caster)
        local unit first
        local real area = 300.
        local real damage = 60 + 20 * level

        if distance > maxDistance then
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set enumGroup = AllocationGroup(292)
            call GroupEnumUnitsInRange(enumGroup, x, y, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)

                if IsUnitInRangeXY(first, x, y, area) and IsAliveNotStrucNotWard(first) and IsUnitEnemy(first, casterPlayer) and not IsUnitInGroup(first, hitGroup) then
                    call GroupAddUnit(hitGroup, first)
                    call UnitDamageTargetEx(caster, first, 7, damage)
                endif
            endloop

            call DeallocateGroup(enumGroup)

            call ApplyArmorDebuff(dummy, x, y, level)
            if ModuloInteger(GetTriggerEvalCount(trig), 2) == 0 then
                call KillUnit(CreateUnit(casterPlayer, 'e02A', x, y, 0))
            endif
            set x = CoordinateX50(x + 200. * Cos(angle * bj_DEGTORAD))
            set y = CoordinateY50(y + 200. * Sin(angle * bj_DEGTORAD))
            call SaveReal(HY, h, HY_KEY_X, x * 1.)
            call SaveReal(HY, h, HY_KEY_Y, y * 1.)

            set distance = distance + 200
            call SaveReal(HY, h, HY_KEY_DISTANCE, distance)
        endif
        set trig = null
        set caster = null
        set dummy = null
        set hitGroup = null
        set enumGroup = null
        set casterPlayer = null
        return false
    endfunction

    function WaveOfTerrorOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x1 = GetUnitX(caster)
        local real y1 = GetUnitY(caster)
        local real x2 = GetSpellTargetX()
        local real y2 = GetSpellTargetY()
        local real angle = AngleBetweenXY(x1, y1, x2, y2)
        local integer level = GetUnitAbilityLevel(caster, 'A17O')
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x1, y1, 0)
        local real maxDistance = 1400. + GetUnitCastRangeBonus(caster) + ModuloReal(GetUnitCastRangeBonus(caster), 200.)

        call UnitAddPermanentAbility(dummy, 'A0AP')
        call SetUnitAbilityLevel(dummy, 'A0AP', level)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_X, x1 * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y1 * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_MAX_DISTANCE, maxDistance)
        call SaveReal(HY, h, HY_KEY_DISTANCE, 0)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(293))
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        set trig = null
        set caster = null
        set dummy = null
    endfunction

endscope
