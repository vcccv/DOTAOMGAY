scope UnstableConcoction

    //***************************************************************************
    //*
    //*  不稳定化合物
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_UNSTABLE_CONCOCTION = GetHeroSKillIndexBySlot(HERO_INDEX_ALCHEMIST, 2)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_REFLECTED = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_RANGE_FX = 32
        private constant integer HY_KEY_BREW_TICKS = 34
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_START_TIME = 442
        private constant integer HY_KEY_CHARGE_DUR = 444
    endglobals

    private function Explode takes unit caster, real chargeDur, real x, real y, boolean selfExplode, integer level, boolean canReflect returns nothing
        local real ratio = RMinBJ(chargeDur, 5.) / 5.
        local real damage = (80. + 70. * level) * ratio
        local real stun = (1. + .75 * level) * ratio
        local unit source = I_X(caster)
        local group g = AllocationGroup(126)
        local unit target

        // 死亡引爆与落地都可能在伤害回调中重入，威力和目标组属于本次爆炸。
        call GroupEnumUnitsInArea(g, x, y, 175, null)
        loop
            set target = FirstOfGroup(g)
            exitwhen target == null
            call GroupRemoveUnit(g, target)
            if IsUnitEnemy(source, GetOwningPlayer(target)) and IsAliveNotStrucNotWard(target) then
                if canReflect and GetUnitAbilityLevel(target, 'A3E9') == 1 and not IsUnitMagicImmune(caster) then
                    call SaveInteger(OtherHashTable2, 'A3E9', '0lvl', level)
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 'targ', caster)
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 'cstr', target)
                    call SaveReal(OtherHashTable2, 'A3E9', '0dur', chargeDur)
                    call ExecuteFunc("UnstableConcoctionOnEchoShellReflect")
                endif
                if UnitHasSpellShield(target) then
                    call UnitRemoveSpellShield(target)
                else
                    call UnitDamageTargetEx(source, target, 2, damage)
                    call CommonUnitAddStun(target, stun, false)
                endif
            endif
        endloop
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\DemolisherFireMissile\\DemolisherFireMissile.mdl", x, y))
        if selfExplode then
            call UnitDamageTargetEx(source, caster, 2, damage)
            call CommonUnitAddStun(caster, stun, false)
        endif
        set source = null
        set target = null
        set g = null
    endfunction

    private function OnProjectileUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit missileDummy = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real chargeDur = LoadReal(HY, h, HY_KEY_CHARGE_DUR)
        local real angle = AngleBetweenXY(GetUnitX(missileDummy), GetUnitY(missileDummy), GetUnitX(target), GetUnitY(target))
        local real x = GetUnitX(missileDummy) + 18 * Cos(angle * bj_DEGTORAD)
        local real y = GetUnitY(missileDummy) + 18 * Sin(angle * bj_DEGTORAD)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        call SetUnitX(missileDummy, x)
        call SetUnitY(missileDummy, y)
        if GetDistanceBetween(x, y, GetUnitX(target), GetUnitY(target)) <= 18 or (GetUnitX(target) == 0 and GetUnitY(target) == 0) then
            call KillUnit(missileDummy)
            call Explode(caster, chargeDur, x, y, false, level, LoadBoolean(HY, h, HY_KEY_IS_REFLECTED))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set caster = null
        set target = null
        set missileDummy = null
        return false
    endfunction

    private function LaunchProjectile takes unit caster, unit target, real chargeDur, integer level, boolean isReflected returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit missileDummy = CreateUnit(GetOwningPlayer(caster), 'h0BD', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missileDummy)
        call SaveReal(HY, h, HY_KEY_CHARGE_DUR, chargeDur * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnProjectileUpdate))

        set missileDummy = null
        set trig = null
    endfunction

    function UnstableConcoctionOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 'cstr')
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 'targ')
        local real chargeDur = LoadReal(OtherHashTable2, 'A3E9', '0dur')
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', '0lvl')

        call LaunchProjectile(caster, target, chargeDur, level, true)
        call PlayLotusReflectEffect(caster)
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set caster = null
        set target = null
    endfunction

    private function ShowCountdownText takes string text, unit target, unit caster returns nothing
        local texttag tag = CreateTextTag()

        call SetTextTagPosUnit(tag, target, 64)
        call SetTextTagColor(tag, 255, 0, 0, 255)
        call SetTextTagVelocity(tag, 0, .0355)
        call SetTextTagFadepoint(tag, .15)
        call SetTextTagPermanent(tag, false)
        call SetTextTagLifespan(tag, .65)
        if (IsUnitAlly(caster, LocalPlayer) or IsPlayerObserverEx(LocalPlayer)) == false then
            set text = ""
        endif
        call SetTextTagText(tag, text, .033)
        call SetTextTagVisibility(tag, true)
        set tag = null
    endfunction

    private function EndBrew takes trigger trig, unit caster returns nothing
        local integer h = GetHandleId(trig)
        call DisableTrigger(trig)
        call ToggleSkill.SetState(caster, 'A1NI', false)
        call ResetUnitVertexColor(caster)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_RANGE_FX))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
    endfunction

    private function OnBrewUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real startTime = LoadReal(HY, h, HY_KEY_START_TIME)
        local real now = GetGameTime()
        local real remaining = 5. - (now - startTime)
        local real chargeDur = RMinBJ(now - startTime, 5.)
        local integer brewTicks = LoadInteger(HY, h, HY_KEY_BREW_TICKS) + 1
        local integer sec
        local string label
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call EndBrew(trig, caster)
            call Explode(caster, chargeDur, GetWidgetX(caster), GetWidgetY(caster), false, level, false)
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == 'A1NH' then
                call LaunchProjectile(caster, GetSpellTargetUnit(), chargeDur, level, false)
                call EndBrew(trig, caster)
            endif
        elseif brewTicks >= 11 then
            // 11 次半秒计时恰为 5.5 秒。先解除死亡监听，防止自爆致死时重复引爆。
            call EndBrew(trig, caster)
            call Explode(caster, 5., GetWidgetX(caster), GetWidgetY(caster), true, level, true)
        else
            call SaveInteger(HY, h, HY_KEY_BREW_TICKS, brewTicks)
            if remaining >= 0 then
                set sec = R2I(remaining)
                set label = I2S(sec)
                if remaining - sec >= .5 then
                    set label = label + ".5"
                else
                    set label = label + ".0"
                endif
                set sec = ModuloInteger(brewTicks, 2) * 75
                call ShowCountdownText(label, caster, caster)
                call SetUnitVertexColorEx(caster, 255, 100 + sec, 100 + sec, -1)
            else
                call SetUnitVertexColorEx(caster, 255, 0, 0, -1)
            endif
        endif

        set trig = null
        set caster = null
        return false
    endfunction

    function UnstableConcoctionOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local string fxPath = "war3mapImported\\UnstableConcoctionRangeDisplay3.mdx"

        if LocalPlayer != GetOwningPlayer(caster) then
            set fxPath = ""
        endif

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_START_TIME, GetGameTime())
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A1NI'))
        call SaveEffectHandle(HY, h, HY_KEY_RANGE_FX, AddSpecialEffectTarget(fxPath, caster, "origin"))
        call TriggerRegisterTimerEvent(trig, .5, true)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnBrewUpdate))

        call SetUnitAbilityLevel(caster, 'A1NH', GetUnitAbilityLevel(caster, 'A1NI'))
        call ToggleSkill.SetState(caster, 'A1NI', true)
        call ShowCountdownText("5.0", caster, caster)

        set caster = null
        set trig = null
    endfunction

endscope
