scope ShadowPoison

    //***************************************************************************
    //*
    //*  暗影剧毒
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SHADOW_POISON = GetHeroSKillIndexBySlot(HERO_INDEX_SHADOW_DEMON, 3)
        constant integer SHADOW_POISON_RELEASE_ABILITY_ID = 'A1S9'

        private unit WaveCaster
        private group WaveHitGroup

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_MAX_STEPS = 10
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_EFFECT = 32
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_HIT_GROUP = 133
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_STACK_COUNT = 627
        private constant integer HY_KEY_EXPIRE_TIME = 628
    endglobals

    function ShadowPoisonOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitAddPermanentAbility(owner, SHADOW_POISON_RELEASE_ABILITY_ID)
        set owner = null
    endfunction

    function ShadowPoisonOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitRemoveAbility(owner, SHADOW_POISON_RELEASE_ABILITY_ID)
        set owner = null
    endfunction

    private function ShadowPoisonDebuffOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer targetHandle = GetHandleId(target)
        local integer stackCount = LoadInteger(HY, targetHandle, HY_KEY_STACK_COUNT)
        local real expireTime = LoadReal(HY, targetHandle, HY_KEY_EXPIRE_TIME)
        local integer level = GetUnitAbilityLevel(caster, 'A1S4')
        local real damage = (5 + level * 15) * Pow(2, IMinBJ(stackCount, 5) - 1)

        if stackCount == 0 then
            set damage = 0
        else
            set damage = damage + IMaxBJ(stackCount - 5, 0) * 50
        endif

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call SaveInteger(HY, targetHandle, HY_KEY_STACK_COUNT, 0)
            call SaveReal(HY, targetHandle, HY_KEY_EXPIRE_TIME, 0 * 1.)
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == SHADOW_POISON_RELEASE_ABILITY_ID then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call SaveInteger(HY, targetHandle, HY_KEY_STACK_COUNT, 0)
                call SaveReal(HY, targetHandle, HY_KEY_EXPIRE_TIME, 0 * 1.)
                if LoadInteger(HY, targetHandle, SHADOW_DEMON_HY_KEY_DISRUPTED_STATE) == 1 then
                    call SetUnitInvulnerable(target, false)
                endif
                call UnitDamageTargetEx(caster, target, 1, damage)
                if LoadInteger(HY, targetHandle, SHADOW_DEMON_HY_KEY_DISRUPTED_STATE) == 1 then
                    call SetUnitInvulnerable(target, true)
                endif
                call CommonTextTag(I2S(R2I(damage)) + "!", 2, target, 0.025, 100, 0, 200, 216)
            endif
        elseif GetGameTime() > expireTime then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call SaveInteger(HY, targetHandle, HY_KEY_STACK_COUNT, 0)
            call SaveReal(HY, targetHandle, HY_KEY_EXPIRE_TIME, 0 * 1.)
            if LoadInteger(HY, targetHandle, SHADOW_DEMON_HY_KEY_DISRUPTED_STATE) == 1 then
                call SetUnitInvulnerable(target, false)
            endif
            call UnitDamageTargetEx(caster, target, 1, damage)
            if LoadInteger(HY, targetHandle, SHADOW_DEMON_HY_KEY_DISRUPTED_STATE) == 1 then
                call SetUnitInvulnerable(target, true)
            endif
            call CommonTextTag(I2S(R2I(damage)) + "!", 2, target, 0.025, 100, 0, 200, 216)
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyShadowPoisonStack takes unit caster, unit target returns nothing
        local trigger t
        local integer h
        local integer targetHandle = GetHandleId(target)

        if LoadInteger(HY, targetHandle, HY_KEY_STACK_COUNT) > 0 then
            call SaveInteger(HY, targetHandle, HY_KEY_STACK_COUNT, LoadInteger(HY, targetHandle, HY_KEY_STACK_COUNT) + 1)
            call SaveReal(HY, targetHandle, HY_KEY_EXPIRE_TIME, (GetGameTime() + 10) * 1.)
        else
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, targetHandle, HY_KEY_STACK_COUNT, 1)
            if IsUnitType(target, UNIT_TYPE_HERO) then
                call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\shamanyouranus-ShadowyMissile.mdl", target, "chest"))
            else
                call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\shamanyouranus-ShadowyMissile.mdl", target, "origin"))
            endif
            call SaveReal(HY, targetHandle, HY_KEY_EXPIRE_TIME, (GetGameTime() + 10) * 1.)
            call TriggerRegisterTimerEvent(t, 0.05, true)
            call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_EFFECT)
            call TriggerRegisterDeathEvent(t, target)
            call TriggerAddCondition(t, Condition(function ShadowPoisonDebuffOnEvent))
        endif

        call CommonTextTag("+" + I2S(LoadInteger(HY, targetHandle, HY_KEY_STACK_COUNT)), 3, target, 0.025, 100, 0, 200, 216)
        call UnitDamageTargetEx(caster, target, 1, 50)
        set t = null
    endfunction

    private function ShadowPoisonHitEnumUnit takes nothing returns nothing
        if IsUnitInGroup(GetEnumUnit(), WaveHitGroup) == false then
            call GroupAddUnit(WaveHitGroup, GetEnumUnit())
            call ApplyShadowPoisonStack(WaveCaster, GetEnumUnit())
        endif
    endfunction

    private function ShadowPoisonWaveOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local integer step = GetTriggerEvalCount(t)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real x = CoordinateX50(GetUnitX(missile) + 20 * Cos(angle))
        local real y = CoordinateY50(GetUnitY(missile) + 20 * Sin(angle))
        local group g
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local unit disruptedTarget

        if step == LoadInteger(HY, h, HY_KEY_MAX_STEPS) then
            call DeallocateGroup(hitGroup)
            call KillUnit(missile)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set TempUnit = caster
            set WaveCaster = caster
            set WaveHitGroup = hitGroup
            call SetUnitX(missile, x)
            call SetUnitY(missile, y)
            set g = AllocationGroup(436)
            call GroupEnumUnitsInArea(g, x, y, 190, Condition(function FilterNonMagicImmuneLivingEnemy))
            set disruptedTarget = LoadUnitHandle(HY, GetHandleId(caster), SHADOW_DEMON_HY_KEY_DISRUPTED_TARGET)
            if disruptedTarget != null then
                if IsUnitInRangeXY(disruptedTarget, x, y, 190) and IsUnitEnemy(disruptedTarget, GetOwningPlayer(caster)) then
                    call GroupAddUnit(g, disruptedTarget)
                endif
            endif
            call ForGroup(g, function ShadowPoisonHitEnumUnit)
            set disruptedTarget = FirstOfGroup(g)
            call DeallocateGroup(g)
        endif

        set t = null
        set caster = null
        set missile = null
        set g = null
        set disruptedTarget = null
        set hitGroup = null
        return false
    endfunction

    function ShadowPoisonOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), tx, ty) * bj_DEGTORAD
        local unit missile = CreateUnit(GetOwningPlayer(caster), 'h0C2', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)
        local real range = 1500. + GetUnitCastRangeBonus(caster)

        call TriggerRegisterTimerEvent(t, 0.02, true)
        call TriggerAddCondition(t, Condition(function ShadowPoisonWaveOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_MAX_STEPS, R2I(range / 20.))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(437))

        set t = null
        set caster = null
        set missile = null
    endfunction

endscope
