scope Telekinesis

    //***************************************************************************
    //*
    //*  隔空取物
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_TELEKINESIS = GetHeroSKillIndexBySlot(HERO_INDEX_RUBICK, 1)

        private integer LandStunLevel

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_MAX_TICKS = 12
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LIFT_FX = 32
        private constant integer HY_KEY_TICK_COUNT = 34
        private constant integer HY_KEY_DEST_X = 47
        private constant integer HY_KEY_DEST_Y = 48
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_MARKER_FX = 176
        private constant integer HY_KEY_START_X = 189
        private constant integer HY_KEY_START_Y = 190
        private constant integer HY_KEY_BOB_OFFSET = 706
        private constant integer HY_KEY_BOB_DIR = 707
        private constant integer HY_KEY_LAND_TARGET_UNIT = 711
    endglobals

    private function TelekinesisLandStunEnumUnit takes nothing returns nothing
        call CommonUnitAddStun(GetEnumUnit(), 0.75 + 0.25 * LandStunLevel, false)
    endfunction

    private function TelekinesisLandOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real tx = LoadReal(HY, h, HY_KEY_DEST_X)
        local real ty = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real sx = LoadReal(HY, h, HY_KEY_START_X)
        local real sy = LoadReal(HY, h, HY_KEY_START_Y)
        local group g = null
        local real stepDist = GetDistanceBetween(sx, sy, tx, ty) / 25
        local integer count = GetTriggerEvalCount(t)
        local real x = sx + stepDist * count * Cos(angle)
        local real y = sy + stepDist * count * Sin(angle)

        if IsUnitType(target, UNIT_TYPE_HERO) then
            // 共享 OtherHashTable 键 99（位移标记）
            call SaveBoolean(OtherHashTable, GetHandleId(target), 99, true)
        endif
        call SetUnitX(target, CoordinateX50(x))
        call SetUnitY(target, CoordinateY50(y))
        if IsUnitModelFlying(target) == false then
            call SetUnitFlyHeight(target, 325 - 13 * count, 0)
        endif

        if count == 25 then
            call SetUnitPositionEx(target, CoordinateX50(tx), CoordinateY50(ty))
            set TempUnit = caster
            set g = AllocationGroup(458)
            call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 325, Condition(function DKX))
            call GroupRemoveUnit(g, target)
            set LandStunLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
            call ForGroup(g, function TelekinesisLandStunEnumUnit)
            call DeallocateGroup(g)
            call KillTreeByCircle(GetUnitX(target), GetUnitY(target), 150)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitX(target), GetUnitY(target)))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_LIFT_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_MARKER_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            if IsUnitModelFlying(target) == false then
                call SetUnitFlyHeight(target, GetUnitDefaultFlyHeight(target), 0)
            endif
            call UnitDecNoPathingCount(target)
        endif

        set t = null
        set caster = null
        set target = null
        set g = null
        return false
    endfunction

    private function StartTelekinesisLand takes unit caster, unit target, unit landTargetUnit, real destX, real destY, effect liftFx, effect markerFx, integer level returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local real tx = destX
        local real ty = destY
        local real angle = AngleBetweenXY(GetUnitX(target), GetUnitY(target), destX, destY) * bj_DEGTORAD

        if GetDistanceBetween(GetUnitX(target), GetUnitY(target), destX, destY) > 375 then
            set tx = GetUnitX(target) + 375 * Cos(angle)
            set ty = GetUnitY(target) + 375 * Sin(angle)
        endif

        call UnitIncNoPathingCount(target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_START_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, GetUnitY(target) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_LIFT_FX, liftFx)
        call SaveEffectHandle(HY, h, HY_KEY_MARKER_FX, markerFx)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call TriggerRegisterTimerEvent(t, 0.02, true)
        call TriggerAddCondition(t, Condition(function TelekinesisLandOnTick))

        set t = null
    endfunction

    private function TelekinesisUpdateOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT)
        local integer maxTicks = LoadInteger(HY, h, HY_KEY_MAX_TICKS)
        local real tx = LoadReal(HY, h, HY_KEY_DEST_X)
        local real ty = LoadReal(HY, h, HY_KEY_DEST_Y)
        local integer bobOffset = LoadInteger(HY, h, HY_KEY_BOB_OFFSET)
        local real angle

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT and C5X(target) == false) then
            call ToggleSkill.SetState(caster, 'A27F', false)
            call StartTelekinesisLand(caster, target, LoadUnitHandle(HY, h, HY_KEY_LAND_TARGET_UNIT), tx, ty, LoadEffectHandle(HY, h, HY_KEY_LIFT_FX), LoadEffectHandle(HY, h, HY_KEY_MARKER_FX), LoadInteger(HY, h, HY_KEY_LEVEL))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == 'A27X' then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_MARKER_FX))
                set angle = AngleBetweenXY(GetUnitX(target), GetUnitY(target), GetSpellTargetX(), GetSpellTargetY()) * bj_DEGTORAD
                if GetDistanceBetween(GetUnitX(target), GetUnitY(target), GetSpellTargetX(), GetSpellTargetY()) > 375 then
                    set tx = GetUnitX(target) + 375 * Cos(angle)
                    set ty = GetUnitY(target) + 375 * Sin(angle)
                else
                    set tx = GetSpellTargetX()
                    set ty = GetSpellTargetY()
                endif
                call SaveEffectHandle(HY, h, HY_KEY_MARKER_FX, AddSpecialEffect("Abilities\\Spells\\Other\\GeneralAuraTarget\\GeneralAuraTarget.mdl", tx, ty))
                call SaveReal(HY, h, HY_KEY_DEST_X, tx * 1.)
                call SaveReal(HY, h, HY_KEY_DEST_Y, ty * 1.)
                call SaveUnitHandle(HY, h, HY_KEY_LAND_TARGET_UNIT, GetSpellTargetUnit())
                call SaveEffectHandle(HY, h, HY_KEY_MARKER_FX, AddSpecialEffectTarget("Abilities\\Spells\\Other\\GeneralAuraTarget\\GeneralAuraTarget.mdl", GetSpellTargetUnit(), "origin"))
            endif
        else
            set tickCount = tickCount + 1
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
            call SetUnitPathing(target, false)
            if LoadInteger(HY, h, HY_KEY_BOB_DIR) == 1 then
                set bobOffset = bobOffset + 3
            else
                set bobOffset = bobOffset - 3
            endif
            call SaveInteger(HY, h, HY_KEY_BOB_OFFSET, bobOffset)
            if bobOffset == 30 then
                call SaveInteger(HY, h, HY_KEY_BOB_DIR, -1)
            elseif bobOffset == -30 then
                call SaveInteger(HY, h, HY_KEY_BOB_DIR, 1)
            endif
            if IsUnitModelFlying(target) == false then
                if tickCount < 15 then
                    call SetUnitFlyHeight(target, tickCount * 20, 0)
                else
                    call SetUnitFlyHeight(target, 300 + bobOffset, 0)
                endif
            endif
            if tickCount > maxTicks - 25 then
                if IsUnitModelFlying(target) == false then
                    call SetUnitFlyHeight(target, 300, 0)
                endif
                call UnitDecNoPathingCount(target)
                call ToggleSkill.SetState(caster, 'A27F', false)
                call StartTelekinesisLand(caster, target, LoadUnitHandle(HY, h, HY_KEY_LAND_TARGET_UNIT), tx, ty, LoadEffectHandle(HY, h, HY_KEY_LIFT_FX), LoadEffectHandle(HY, h, HY_KEY_MARKER_FX), LoadInteger(HY, h, HY_KEY_LEVEL))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartTelekinesis takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, 'A27F')
        local real duration = 1.25 + 0.25 * level
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)

        set duration = CommonUnitAddStun(target, duration, false)
        call ToggleSkill.SetState(caster, 'A27F', true)
        call UnitIncNoPathingCount(target)

        if IsUnitModelFlying(target) == false then
            call UnitAddPermanentAbility(target, 'Amrf')
            call UnitRemoveAbility(target, 'Amrf')
        endif

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_LAND_TARGET_UNIT, target)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, R2I(duration / 0.02))
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_BOB_OFFSET, 0)
        call SaveInteger(HY, h, HY_KEY_BOB_DIR, 1)
        call SaveReal(HY, h, HY_KEY_DEST_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, GetUnitY(target) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_LIFT_FX, AddSpecialEffectTarget("war3mapImported\\AntiGravityTarget.mdx", target, "origin"))
        call SaveEffectHandle(HY, h, HY_KEY_MARKER_FX, AddSpecialEffect("Abilities\\Spells\\Other\\GeneralAuraTarget\\GeneralAuraTarget.mdl", GetUnitX(target), GetUnitY(target)))
        call TriggerRegisterTimerEvent(t, 0.02, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function TelekinesisUpdateOnEvent))

        set caster = null
        set target = null
        set t = null
        set dummy = null
    endfunction

    function TelekinesisOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartTelekinesis()
        endif
    endfunction

endscope
