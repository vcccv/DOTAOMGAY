scope KineticField

    globals
        private constant integer KINETIC_FIELD_ABILITY_ID = 'A1SU'
        private constant real FIELD_RADIUS = 325

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_CENTER_X = 6
        private constant integer HY_KEY_CENTER_Y = 7
        private constant integer HY_KEY_FX = 32

        private real enumCenterX = 0.
        private real enumCenterY = 0.
    endglobals

    private function PushBoundaryUnitFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        local real sx = enumCenterX
        local real sy = enumCenterY
        local real x
        local real y
        local real angle
        local real dist

        if IsUnitMagicImmune(target) == false and IsUnitEnemy(TempUnit, GetOwningPlayer(target)) and IsAliveNotStrucNotWard(target) then
            set dist = GetDistanceBetween(sx, sy, GetUnitX(target), GetUnitY(target))
            set angle = AngleBetweenXY(sx, sy, GetUnitX(target), GetUnitY(target)) * bj_DEGTORAD
            if dist > FIELD_RADIUS then
                set x = GetUnitX(target) + 11 * Cos(angle)
                set y = GetUnitY(target) + 11 * Sin(angle)
            else
                set x = GetUnitX(target) - 11 * Cos(angle)
                set y = GetUnitY(target) - 11 * Sin(angle)
            endif
            call SetUnitX(target, x)
            call SetUnitY(target, y)
        endif

        set target = null
        return false
    endfunction

    private function OnFieldActiveTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real sx = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real sy = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local real x
        local real y
        local integer i = 0
        local group g
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if GetTriggerEvalCount(t) > 50 * (2 + .6 * level) then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set g = AllocationGroup(442)
            set enumCenterX = sx
            set enumCenterY = sy
            set TempUnit = caster
            loop
            exitwhen i > 16
                set x = sx + FIELD_RADIUS * Cos(bj_DEGTORAD * 360. * i / 16.)
                set y = sy + FIELD_RADIUS * Sin(bj_DEGTORAD * 360. * i / 16.)
                call GroupEnumUnitsInRange(g, x, y, 75, Condition(function PushBoundaryUnitFilter))
                set i = i + 1
            endloop
            call DeallocateGroup(g)
            set g = null
        endif

        set t = null
        set caster = null
        return false
    endfunction

    private function OnFieldFormed takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real sx = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real sy = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffect("war3mapImported\\KineticField_FX_Stand.mdx", sx, sy))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_CENTER_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, sy * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(t, .02, true)
        call TriggerAddCondition(t, Condition(function OnFieldActiveTick))

        set t = null
        set caster = null
        return false
    endfunction

    function KineticFieldOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local real sx = GetSpellTargetX()
        local real sy = GetSpellTargetY()

        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffect("war3mapImported\\KineticField_FX_Start.mdx", sx, sy))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_CENTER_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, sy * 1.)
        call TriggerRegisterTimerEvent(t, 1.2, false)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, KINETIC_FIELD_ABILITY_ID))
        call TriggerAddCondition(t, Condition(function OnFieldFormed))
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 5.5, sx, sy, 325)

        set t = null
        set caster = null
    endfunction

endscope
