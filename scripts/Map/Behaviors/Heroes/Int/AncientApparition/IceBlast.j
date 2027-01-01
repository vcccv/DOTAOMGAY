scope IceBlast

    //***************************************************************************
    //*
    //*  冰晶爆轰
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ICE_BLAST = GetHeroSKillIndexBySlot(HERO_INDEX_ANCIENT_APPARITION, 4)

        private integer BlastLevel
        private unit BlastCaster

        private constant integer HY_KEY_DEBUFF_CASTER = 0
        private constant integer HY_KEY_DEBUFF_EXPIRE = 0
        private constant integer HY_KEY_DEBUFF_TICKS = 0
        private constant integer HY_KEY_TRACER_LEVEL = 0
        private constant integer HY_KEY_TRACER_ABILITY = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_AOE_FX = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_GROUND_FX = 32
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48
        private constant integer HY_KEY_LAUNCH_TIME = 431
        private constant integer HY_KEY_BLAST_RADIUS = 432
        private constant integer HY_KEY_FOG_MODIFIER = 440
    endglobals

    private function IceBlastDebuffOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit killDummy
        local string shatterFx
        local real expireTime = LoadReal(HY, h, HY_KEY_DEBUFF_EXPIRE)
        local integer ticks = LoadInteger(HY, h, HY_KEY_DEBUFF_TICKS)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnitRemoveAbility(target, 'A1JA')
            call UnitRemoveAbility(target, 'B0CD')
            call RemoveSavedHandle(HY, GetHandleId(target), 'A1MI')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            if GetGameTime() > expireTime then
                call UnitRemoveAbility(target, 'A1JA')
                call UnitRemoveAbility(target, 'B0CD')
                call RemoveSavedHandle(HY, GetHandleId(target), 'A1MI')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                set ticks = ticks + 1
                call SaveInteger(HY, h, HY_KEY_DEBUFF_TICKS, ticks)
                if ModuloInteger(ticks, 10) == 0 then
                    call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_DEBUFF_CASTER), target, 1, 5 + 10 * level)
                endif
            endif
        else
            if GetUnitAbilityLevel(target, 'A1JA') == 0 then
                if GetTriggerEvalCount(t) > 4 then
                    call UnitRemoveAbility(target, 'A1JA')
                    call UnitRemoveAbility(target, 'B0CD')
                    call RemoveSavedHandle(HY, GetHandleId(target), 'A1MI')
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(t)
                endif
            elseif GetOwningPlayer(target) != GetOwningPlayer(GetEventDamageSource()) and GetUnitState(target, UNIT_STATE_MAX_LIFE) * (0.09 + 0.01 * level) > GetWidgetLife(target) and LoadInteger(HY, GetHandleId(target), 2485) != 1 then
                call RemoveSavedHandle(HY, GetHandleId(target), 'A1MI')
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call UnitRemoveAbility(target, 'A1JA')
                call UnitRemoveAbility(target, 'B0CD')
                set shatterFx = "Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl"
                call DestroyEffect(AddSpecialEffectTarget(shatterFx, target, "overhead"))
                call DestroyEffect(AddSpecialEffectTarget(shatterFx, target, "chest"))
                call DestroyEffect(AddSpecialEffectTarget(shatterFx, target, "origin"))
                set killDummy = CreateUnit(GetOwningPlayer(GetEventDamageSource()), 'e00E', 0, 0, 0)
                if IsUnitType(target, UNIT_TYPE_SUMMONED) == false then
                    call UnitRemoveBuffs(target, true, true)
                endif
                call UnitRemoveAbility(target, 'Aetl')
                call UnitDamageTargetEx(killDummy, target, 4, 100000000.)
                set killDummy = null
            endif
        endif

        set t = null
        set target = null
        return false
    endfunction

    private function ApplyIceBlastFrostbite takes unit caster, unit target returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A1MI') + GetUnitAbilityLevel(caster, 'A2QE')
        local trigger t = null
        local integer h
        local real duration = 7 + level

        if GetUnitAbilityLevel(caster, 'A2QE') > 0 then
            set duration = 17
        endif

        if level > 0 and IsUnitType(target, UNIT_TYPE_HERO) and not IsUnitWard(target) then
            if HaveSavedHandle(HY, GetHandleId(target), 'A1MI') then
                set t = LoadTriggerHandle(HY, GetHandleId(target), 'A1MI')
                set h = GetHandleId(t)
            else
                set t = CreateTrigger()
                set h = GetHandleId(t)
                call FlushChildHashtable(HY, h)
                call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
                call TriggerAddCondition(t, Condition(function IceBlastDebuffOnEvent))
                call TriggerRegisterDeathEvent(t, target)
                call TriggerRegisterTimerEvent(t, 0.1, true)
                call SaveReal(HY, h, HY_KEY_DEBUFF_EXPIRE, GetGameTime() + duration * 1.)
                call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
                call UnitAddPermanentAbility(target, 'A1JA')
                call SaveTriggerHandle(HY, GetHandleId(target), 'A1MI', t)
            endif
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            call SaveUnitHandle(HY, h, HY_KEY_DEBUFF_CASTER, caster)
            call CXR(target, duration)
        endif

        set t = null
    endfunction

    private function IceBlastExplosionEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        call ApplyIceBlastFrostbite(BlastCaster, target)
        call UnitDamageTargetEx(BlastCaster, target, 1, 150 + 100 * BlastLevel)
        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\PlasmaShot.mdl", target, "chest"))

        set target = null
    endfunction

    private function IceBlastPathEnumUnit takes nothing returns nothing
        call ApplyIceBlastFrostbite(BlastCaster, GetEnumUnit())
    endfunction

    private function IceBlastProjectileOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real radius = LoadReal(HY, h, HY_KEY_BLAST_RADIUS)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real x = GetUnitX(missile) + 30 * Cos(angle)
        local real y = GetUnitY(missile) + 30 * Sin(angle)
        local group g
        local fogmodifier fm

        if GetDistanceBetween(x, y, tx, ty) < 35 or x != CoordinateX50(x) or y != CoordinateY50(y) then
            set x = tx
            set y = ty
            call SetUnitX(missile, x)
            call SetUnitY(missile, y)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_AOE_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_GROUND_FX))
            set fm = LoadFogModifierHandle(HY, h, HY_KEY_FOG_MODIFIER)
            call FogModifierStop(fm)
            call DestroyFogModifier(fm)
            set fm = null
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call KillUnit(missile)
            set TempUnit = caster
            set BlastCaster = caster
            set BlastLevel = level
            set g = AllocationGroup(424)
            call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function IceBlastExplosionEnumUnit)
            call DeallocateGroup(g)
            set g = null
        else
            call SetUnitX(missile, x)
            call SetUnitY(missile, y)
            set TempUnit = caster
            set BlastCaster = caster
            set BlastLevel = level
            set g = AllocationGroup(425)
            call GroupEnumUnitsInArea(g, x, y, 300, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function IceBlastPathEnumUnit)
            call DeallocateGroup(g)
            set g = null
        endif

        set t = null
        set missile = null
        set caster = null
        return false
    endfunction

    private function LaunchIceBlastProjectile takes unit caster, real tx, real ty, real elapsed, effect groundFx, fogmodifier fm, integer level, real visualRadius returns nothing
        local real angle = Atan2(ty - GetUnitY(caster), tx - GetUnitX(caster))
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit missile = CreateUnit(GetOwningPlayer(caster), 'h0B6', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)
        local real radius = RMinBJ(275 + 25 * elapsed * 2, 1000)
        local real dist = GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), tx, ty)
        local string aoeModel = ""
        local effect aoeFx

        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            set aoeModel = "H\\AA\\IceBlastAoE.mdx"
        endif
        set aoeFx = AddSpecialEffect(aoeModel, tx, ty)
        call EXSetEffectSize(aoeFx, 0.25 * visualRadius / 100.)
        call SaveEffectHandle(HY, h, HY_KEY_AOE_FX, aoeFx)
        set aoeFx = null

        if IsUnitEnemy(missile, LocalPlayer) and IsPlayerObserverEx(LocalPlayer) == false then
            call UnitSetUsesAltIcon(missile, true)
        endif
        call TriggerRegisterTimerEvent(t, RMinBJ(2. / (dist / 30), 0.04), true)
        call TriggerAddCondition(t, Condition(function IceBlastProjectileOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_BLAST_RADIUS, radius * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveFogModifierHandle(HY, h, HY_KEY_FOG_MODIFIER, fm)
        call SaveEffectHandle(HY, h, HY_KEY_GROUND_FX, groundFx)
        call ToggleSkill.SetState(caster, 'A1MI', false)

        set t = null
        set missile = null
    endfunction

    private function IceBlastTracerOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit tracer = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real elapsed = GetGameTime() - LoadReal(HY, h, HY_KEY_LAUNCH_TIME)
        local real visualRadius
        local string groundModel
        local fogmodifier fm
        local effect groundFx
        local real rawX = GetUnitX(tracer) + 30 * Cos(angle)
        local real rawY = GetUnitY(tracer) + 30 * Sin(angle)
        local real x = CoordinateX50(rawX)
        local real y = CoordinateY50(rawY)
        local integer level = LoadInteger(HY, h, HY_KEY_TRACER_LEVEL)

        call SetUnitX(tracer, x)
        call SetUnitY(tracer, y)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A1MN') or x != rawX or y != rawY then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call RemoveUnit(tracer)
            set visualRadius = RMinBJ(25 + 250 + 50 * elapsed, 1000)
            set groundModel = ""
            if IsPlayerAlly(GetOwningPlayer(caster), LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
                set groundModel = "war3mapImported\\IceWindGroundFX.mdl"
            endif
            set fm = CreateFogModifierRadius(GetOwningPlayer(caster), FOG_OF_WAR_VISIBLE, x, y, 500, true, true)
            call FogModifierStart(fm)
            set groundFx = AddSpecialEffect(groundModel, x, y)
            call LaunchIceBlastProjectile(caster, x, y, elapsed, groundFx, fm, level, visualRadius)
            set fm = null
            set groundFx = null
        endif

        set t = null
        set tracer = null
        set caster = null
        return false
    endfunction

    function IceBlastOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local real angle = Atan2(ty - GetUnitY(caster), tx - GetUnitX(caster))
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit tracer = CreateUnit(GetOwningPlayer(caster), 'H0B8', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)

        if IsUnitEnemy(tracer, LocalPlayer) and IsPlayerObserverEx(LocalPlayer) == false then
            call UnitSetUsesAltIcon(tracer, true)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, tracer)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_LAUNCH_TIME, GetGameTime() * 1.)
        call TriggerRegisterTimerEvent(t, 0.02, true)
        call SaveInteger(HY, h, HY_KEY_TRACER_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveInteger(HY, h, HY_KEY_TRACER_ABILITY, GetSpellAbilityId())
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function IceBlastTracerOnTick))
        call SetUnitColor(tracer, GetPlayerColor(Player(14)))
        call ToggleSkill.SetState(caster, 'A1MI', true)

        set caster = null
        set t = null
        set tracer = null
    endfunction

endscope
