
scope FireSpirits

    globals
        constant integer SKILL_INDEX_FIRE_SPIRITS = GetHeroSKillIndexBySlot(HERO_INDEX_PHOENIX, 2)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_HIDE_UNIT = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_TICK = 34
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48
        private constant integer HY_KEY_SPIRIT_1 = 393
        private constant integer HY_KEY_SPIRIT_2 = 394
        private constant integer HY_KEY_SPIRIT_3 = 395
        private constant integer HY_KEY_SPIRIT_4 = 396
        private constant integer HY_KEY_POWER = 685
    endglobals

    function FireSpiritsOnLearn takes nothing returns nothing
        call UnitAddPermanentAbility(GetTriggerUnit(), 'A1YX')
        call SetUnitAbilityLevel(GetTriggerUnit(), 'A1YX', GetUnitAbilityLevel(GetTriggerUnit(), 'A331'))
    endfunction

    private function OnBurnDotTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer remaining = LoadInteger(ObjectHashTable, h, 0)
        local unit target = LoadUnitHandle(ObjectHashTable, h, 0)
        if remaining <= 1 or IsUnitMagicImmune(target) or IsUnitDeath(target) then
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(target), 'A1YX')
            call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, 2))
            call DestroyTimerAndFlushHT_P(tm)
            call UnitRemoveAbility(target, 'C010')
            call UnitRemoveAbility(target, 'D010')
            set tm = null
            set target = null
            return
        endif
        if remaining / 4 == remaining / 4. then
            call UnitDamageTargetEx(LoadUnitHandle(ObjectHashTable, h, 1), target, 1, LoadInteger(ObjectHashTable, h, 1))
        endif
        call SaveInteger(ObjectHashTable, h, 0, remaining - 1)
        set tm = null
        set target = null
    endfunction

    private function ApplyBurnDot takes unit caster, unit target, integer level returns nothing
        local timer tm = LoadTimerHandle(ObjectHashTable, GetHandleId(target), 'A1YX')
        local integer h
        if tm != null then
            call SaveInteger(ObjectHashTable, GetHandleId(tm), 0, 16)
        else
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(ObjectHashTable, h, 0, target)
            call SaveUnitHandle(ObjectHashTable, h, 1, caster)
            call SaveEffectHandle(ObjectHashTable, h, 2, AddSpecialEffectTarget("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", target, "chest"))
            call SaveInteger(ObjectHashTable, h, 0, 16)
            call SaveInteger(ObjectHashTable, h, 1, level * 20 - 5)
            call TimerStart(tm, .25, true, function OnBurnDotTick)
            call SaveTimerHandle(ObjectHashTable, GetHandleId(target), 'A1YX', tm)
        endif
        set tm = null
    endfunction

    private function ApplySpiritHit takes unit target, integer level returns nothing
        call ApplyBurnDot(Temp__ArrayUnit[0], target, level)
        call UnitAddPermanentAbility(target, 'C010')
    endfunction

    private function OnSpiritImpactFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        local unit caster = Temp__ArrayUnit[0]
        if IsAliveNotStrucNotWard(target) and IsUnitEnemy(caster, GetOwningPlayer(target)) and IsUnitMagicImmune(target) == false then
            call UnitAddAbilityToTimed(target, 'A45O' - 1 + TempInt, 1, 4, 0)
            call ApplySpiritHit(target, TempInt)
        endif
        set target = null
        set caster = null
        return false
    endfunction

    private function OnHideMissileDummy takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local unit dummy = LoadUnitHandle(HY, GetHandleId(tm), HY_KEY_HIDE_UNIT)
        call ShowUnit(dummy, false)
        call FlushChildHashtable(HY, GetHandleId(tm))
        call DestroyTimer(tm)
        set dummy = null
        set tm = null
    endfunction

    private function HideMissileDummyLater takes unit dummy, real delay returns nothing
        local timer tm = CreateTimer()
        call TimerStart(tm, delay, false, function OnHideMissileDummy)
        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_HIDE_UNIT, dummy)
        set tm = null
    endfunction

    private function ExplodeSpirit takes unit caster, unit missileDummy, real x, real y, integer level returns nothing
        set Temp__ArrayUnit[0] = caster
        set TempInt = level
        call GroupEnumUnitsInArea(AK, x, y, 175, Condition(function OnSpiritImpactFilter))
        call DestroyEffect(AddSpecialEffect("war3mapImported\\Firaga_2.mdx", x, y))
        call KillUnit(missileDummy)
        call HideMissileDummyLater(missileDummy, 1.)
    endfunction

    private function OnSpiritFlyTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit spirit = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_1)
        local real tx
        local real ty
        local real x
        local real y
        local real angle
        local real step = 18
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
            call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
            call RemoveSavedHandle(HY, h, HY_KEY_TARGET)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, null)
        elseif target == null then
            set tx = LoadReal(HY, h, HY_KEY_TARGET_X)
            set ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        else
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
        endif
        set angle = AngleBetweenXY(GetUnitX(spirit), GetUnitY(spirit), tx, ty)
        call SetUnitFacing(spirit, angle)
        set angle = angle * bj_DEGTORAD
        set x = GetWidgetX(spirit) + step * Cos(angle)
        set y = GetWidgetY(spirit) + step * Sin(angle)
        call SetUnitX(spirit, x)
        call SetUnitY(spirit, y)
        if GetDistanceBetween(x, y, tx, ty) < step * 2 then
            call ExplodeSpirit(caster, spirit, x, y, level)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set target = null
        set spirit = null
        return false
    endfunction

    private function LaunchSpirit takes unit caster, unit spirit, unit target, real power, unit dummy, integer level returns nothing
        local trigger trig = null
        local integer h
        if caster == target then
            call KillUnit(spirit)
            call ShowUnit(spirit, false)
            return
        endif
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SetUnitVertexColor(spirit, 255, 255, 255, 255)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnSpiritFlyTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_1, spirit)
        call SaveReal(HY, h, HY_KEY_TARGET_X, GetSpellTargetX() * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, GetSpellTargetY() * 1.)
        call SaveReal(HY, h, HY_KEY_POWER, power * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        set trig = null
    endfunction

    private function OnOrbitTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer tick = LoadInteger(HY, h, HY_KEY_TICK)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local unit spirit1 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_1)
        local unit spirit2 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_2)
        local unit spirit3 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_3)
        local unit spirit4 = LoadUnitHandle(HY, h, HY_KEY_SPIRIT_4)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real x
        local real y
        local real angularStep = -1. * 360. * .02 / 4.
        local real orbitAngle
        local real baseAngle
        local real power = LoadReal(HY, h, HY_KEY_POWER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)

        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == 'A1Z2' then
                if IsUnitDeath(spirit1) == false then
                    call LaunchSpirit(caster, spirit1, GetSpellTargetUnit(), power, dummy, level)
                    call RemoveSavedHandle(HY, h, HY_KEY_SPIRIT_1)
                elseif IsUnitDeath(spirit2) == false then
                    call LaunchSpirit(caster, spirit2, GetSpellTargetUnit(), power, dummy, level)
                    call RemoveSavedHandle(HY, h, HY_KEY_SPIRIT_2)
                elseif IsUnitDeath(spirit3) == false then
                    call LaunchSpirit(caster, spirit3, GetSpellTargetUnit(), power, dummy, level)
                    call RemoveSavedHandle(HY, h, HY_KEY_SPIRIT_3)
                elseif IsUnitDeath(spirit4) == false then
                    call LaunchSpirit(caster, spirit4, GetSpellTargetUnit(), power, dummy, level)
                    call RemoveSavedHandle(HY, h, HY_KEY_SPIRIT_4)
                    call ToggleSkill.SetState(caster, 'A1YX', false)
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                endif
            elseif GetSpellAbilityId() == 'A1RK' or GetSpellAbilityId() == 'A43H' then
                if spirit1 != null and IsUnitDeath(spirit1) == false then
                    call LaunchSpirit(caster, spirit1, caster, power, dummy, level)
                endif
                if spirit2 != null and IsUnitDeath(spirit2) == false then
                    call LaunchSpirit(caster, spirit2, caster, power, dummy, level)
                endif
                if spirit3 != null and IsUnitDeath(spirit3) == false then
                    call LaunchSpirit(caster, spirit3, caster, power, dummy, level)
                endif
                if spirit4 != null and IsUnitDeath(spirit4) == false then
                    call LaunchSpirit(caster, spirit4, caster, power, dummy, level)
                endif
                call ToggleSkill.SetState(caster, 'A1YX', false)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        else
            set tick = tick + 1
            call SaveInteger(HY, h, HY_KEY_TICK, tick)
            if spirit1 != null and IsUnitDeath(spirit1) == false then
                set baseAngle = 360. * 4 / 4.
                set orbitAngle = baseAngle + angularStep * tick
                set x = CoordinateX50(sx + 200 * Cos(orbitAngle * bj_DEGTORAD))
                set y = CoordinateY50(sy + 200 * Sin(orbitAngle * bj_DEGTORAD))
                call SetUnitFacing(spirit1, orbitAngle - 90)
                call SetUnitX(spirit1, x)
                call SetUnitY(spirit1, y)
            endif
            if spirit2 != null and IsUnitDeath(spirit2) == false then
                set baseAngle = 360. * 3 / 4.
                set orbitAngle = baseAngle + angularStep * tick
                set x = CoordinateX50(sx + 200 * Cos(orbitAngle * bj_DEGTORAD))
                set y = CoordinateY50(sy + 200 * Sin(orbitAngle * bj_DEGTORAD))
                call SetUnitFacing(spirit2, orbitAngle - 90)
                call SetUnitX(spirit2, x)
                call SetUnitY(spirit2, y)
            endif
            if spirit3 != null and IsUnitDeath(spirit3) == false then
                set baseAngle = 360. * 2 / 4.
                set orbitAngle = baseAngle + angularStep * tick
                set x = CoordinateX50(sx + 200 * Cos(orbitAngle * bj_DEGTORAD))
                set y = CoordinateY50(sy + 200 * Sin(orbitAngle * bj_DEGTORAD))
                call SetUnitFacing(spirit3, orbitAngle - 90)
                call SetUnitX(spirit3, x)
                call SetUnitY(spirit3, y)
            endif
            if spirit4 != null and IsUnitDeath(spirit4) == false then
                set baseAngle = 360. * 1 / 4.
                set orbitAngle = baseAngle + angularStep * tick
                set x = CoordinateX50(sx + 200 * Cos(orbitAngle * bj_DEGTORAD))
                set y = CoordinateY50(sy + 200 * Sin(orbitAngle * bj_DEGTORAD))
                call SetUnitFacing(spirit4, orbitAngle - 90)
                call SetUnitX(spirit4, x)
                call SetUnitY(spirit4, y)
            endif
            if tick > 800 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
                if spirit1 != null and IsUnitDeath(spirit1) == false then
                    call LaunchSpirit(caster, spirit1, caster, power, dummy, level)
                endif
                if spirit2 != null and IsUnitDeath(spirit2) == false then
                    call LaunchSpirit(caster, spirit2, caster, power, dummy, level)
                endif
                if spirit3 != null and IsUnitDeath(spirit3) == false then
                    call LaunchSpirit(caster, spirit3, caster, power, dummy, level)
                endif
                if spirit4 != null and IsUnitDeath(spirit4) == false then
                    call LaunchSpirit(caster, spirit4, caster, power, dummy, level)
                endif
                call ToggleSkill.SetState(caster, 'A1YX', false)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            else
                call SaveReal(HY, h, HY_KEY_POWER, RMinBJ(.25 + .75 * (I2R(tick) / 500.), 1))
                if tick == 625 then
                    call BYX(snd_FireSpiritsExpire, GetOwningPlayer(caster))
                endif
                if tick > 600 then
                    if ModuloInteger(tick, 10) == 0 or ModuloInteger(tick, 10) == 1 or ModuloInteger(tick, 10) == 2 or ModuloInteger(tick, 10) == 3 or ModuloInteger(tick, 10) == 4 then
                        call SetUnitVertexColor(spirit1, 255, 0, 0, 255)
                        call SetUnitVertexColor(spirit2, 255, 0, 0, 255)
                        call SetUnitVertexColor(spirit3, 255, 0, 0, 255)
                        call SetUnitVertexColor(spirit4, 255, 0, 0, 255)
                    else
                        call SetUnitVertexColor(spirit1, 255, 255, 255, 255)
                        call SetUnitVertexColor(spirit2, 255, 255, 255, 255)
                        call SetUnitVertexColor(spirit3, 255, 255, 255, 255)
                        call SetUnitVertexColor(spirit4, 255, 255, 255, 255)
                    endif
                endif
            endif
        endif
        set trig = null
        set caster = null
        set spirit1 = null
        set spirit2 = null
        set spirit3 = null
        set spirit4 = null
        set dummy = null
        return false
    endfunction

    // 烈火精灵
    function FireSpiritsOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real x
        local real y
        local unit spirit1
        local unit spirit2
        local unit spirit3
        local unit spirit4
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', sx, sy, 0)
        call SetWidgetLife(caster, GetWidgetLife(caster) - GetWidgetLife(caster) * .15)
        call ToggleSkill.SetState(caster, 'A1YX', true)

        set x = GetUnitX(caster) + 200 * Cos(bj_DEGTORAD * 360 * 4 / 4. * -1.)
        set y = GetUnitY(caster) + 200 * Sin(bj_DEGTORAD * 360 * 4 / 4. * -1.)
        set spirit1 = CreateUnit(GetOwningPlayer(caster), 'h0CU', x, y, 360 * 4 / 4. * -1.)
        set x = GetUnitX(caster) + 200 * Cos(bj_DEGTORAD * 360 * 3 / 4. * -1.)
        set y = GetUnitY(caster) + 200 * Sin(bj_DEGTORAD * 360 * 3 / 4. * -1.)
        set spirit2 = CreateUnit(GetOwningPlayer(caster), 'h0CU', x, y, 360 * 3 / 4. * -1.)
        set x = GetUnitX(caster) + 200 * Cos(bj_DEGTORAD * 360 * 2 / 4. * -1.)
        set y = GetUnitY(caster) + 200 * Sin(bj_DEGTORAD * 360 * 2 / 4. * -1.)
        set spirit3 = CreateUnit(GetOwningPlayer(caster), 'h0CU', x, y, 360 * 2 / 4. * -1.)
        set x = GetUnitX(caster) + 200 * Cos(bj_DEGTORAD * 360 * 1 / 4. * -1.)
        set y = GetUnitY(caster) + 200 * Sin(bj_DEGTORAD * 360 * 1 / 4. * -1.)
        set spirit4 = CreateUnit(GetOwningPlayer(caster), 'h0CU', x, y, 360 * 1 / 4. * -1.)
        call SetUnitScale(spirit1, 2.25, 2.25, 2.25)
        call SetUnitScale(spirit2, 2.25, 2.25, 2.25)
        call SetUnitScale(spirit3, 2.25, 2.25, 2.25)
        call SetUnitScale(spirit4, 2.25, 2.25, 2.25)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnOrbitTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_1, spirit1)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_2, spirit2)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_3, spirit3)
        call SaveUnitHandle(HY, h, HY_KEY_SPIRIT_4, spirit4)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        set trig = null
        set caster = null
        set spirit1 = null
        set spirit2 = null
        set spirit3 = null
        set spirit4 = null
        set dummy = null
    endfunction

endscope
