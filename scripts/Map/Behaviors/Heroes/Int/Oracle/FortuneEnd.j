
scope FortuneEnd

    globals
        constant integer SKILL_INDEX_FORTUNE_END = GetHeroSKillIndexBySlot(HERO_INDEX_ORACLE, 1)
        constant integer FORTUNE_END_TARGET_BUFF_ID = 'B0GT'
        key ORACLE_FORTUNE_END_KEY

        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_MISSILE_DUMMY = 45
        private constant integer HY_KEY_DEATH_X = 356
        private constant integer HY_KEY_DEATH_Y = 357
        private constant integer HY_KEY_CHANNEL_START = 358
        private constant integer HY_KEY_EFFECT_TRIGGERED = 360
        private constant integer HY_KEY_CHANNEL_TARGET = 796
    endglobals

    function FortuneEndBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local unit caster = Event.GetBuffSourceUnit()
        local ability abil = Event.GetTriggerAbility()

        call UnitIncRootCount(owner)
        set Table[GetHandleId(abil)].boolean[ROOT_BUFF_KEY] = true
        if not IsUnitTruesightImmunity(owner) then
            call UnitShareInvisVision(owner, GetOwningPlayer(caster), -1)
        endif

        set abil = null
        set caster = null
        set owner = null
    endfunction

    function FortuneEndBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local ability abil = Event.GetTriggerAbility()
        local unit caster = GetBuffSource(abil)

        call UnitDecRootCount(owner)
        call Table[GetHandleId(abil)].boolean.remove(ROOT_BUFF_KEY)
        if not IsUnitTruesightImmunity(owner) then
            call UnitUnShareInvisVision(owner, GetOwningPlayer(caster), -1)
        endif

        set abil = null
        set caster = null
        set owner = null
    endfunction

    function FortuneEndOnInitializer takes nothing returns nothing
        call ResgiterAbilityMethodSimple(FORTUNE_END_TARGET_BUFF_ID, "FortuneEndBuffOnAdd", "FortuneEndBuffOnRemove")
    endfunction

    function FortuneEndOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local real duration = Table[GetHandleId(caster)].real[ORACLE_FORTUNE_END_KEY]
        local unit dummy
        local real area = 350.
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local integer level = Table[GetHandleId(caster)].integer[ORACLE_FORTUNE_END_KEY]
        local real damage = 40 + 60 * level
        local boolean isAlly = IsUnitAlly(caster, GetOwningPlayer(target))

        init_group_variable()

        set dummy = CreateUnit(GetOwningPlayer(caster), 'o00Z', tx, ty, 0)
        call UnitApplyTimedLife(dummy, 'BTLF', .5)
        call UnitAddAbility(dummy, 'A594')
        call MHAbility_SetLevelDefDataReal('A594', 1, ABILITY_LEVEL_DEF_DATA_NORMAL_DUR, duration)
        call MHAbility_SetLevelDefDataReal('A594', 1, ABILITY_LEVEL_DEF_DATA_HERO_DUR, duration)

        if not UnitHasSpellShield(target) then
            start_group_enum(tx, ty, area)
            if IsUnitInRangeXY(first, tx, ty, area) and IsAliveNotStrucNotWard(first) then
                if IsUnitEnemy(first, GetOwningPlayer(caster)) then
                    call AttachEffectUntilDeathOrTimeout("war3mapImported\\FortunesEndTarget.mdx", first, "origin", 3)
                    if not IsUnitMagicImmune(first) then
                        call UnitDispelBuffs(first, true)
                        call UnitRemoveAbility(first, 'A2T4')
                        call UnitDamageTargetEx(caster, first, 1, damage)
                        call UnitAddBuffByPolarity(caster, first, FORTUNE_END_TARGET_BUFF_ID, level, duration, true, BUFF_LEVEL1)
                    endif
                elseif isAlly then
                    call UnitDispelBuffs(first, false)
                    call AttachEffectUntilDeathOrTimeout("war3mapImported\\FortunesEndTarget.mdx", first, "origin", 3)
                endif
            endif
            end_group_enum()
        else
            call UnitRemoveSpellShield(target)
        endif

        if GetUnitAbilityLevel(target, 'A3E9') == 1 and not IsUnitMagicImmune(target) and not LoadBoolean(HY, GetHandleId(GetTriggeringTrigger()), 0) then
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
            call SaveReal(OtherHashTable2, 'A3E9', 0, duration)
            call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
            call ExecuteFunc("FortuneEndOnEchoShellReflect")
        endif

        set dummy = LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_MISSILE_DUMMY)
        call S9V(dummy, duration)
        call SetUnitTimeScale(dummy, .8)

        set dummy = null
        set caster = null
        set target = null
    endfunction

    private function OnReflectMissileSlowAnim takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        call SetUnitTimeScale(LoadUnitHandle(HY, GetHandleId(tm), 0), .1)
        call FlushChildHashtable(HY, GetHandleId(tm))
        call DestroyTimer(tm)
        set tm = null
    endfunction

    function FortuneEndOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local real duration = LoadReal(OtherHashTable2, 'A3E9', 0)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real angle = RadianBetweenXY(sx, sy, tx, ty)
        local unit missileDummy
        local trigger trig
        local timer tm

        set sx = sx + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_X) * Cos(angle)
        set sy = sy + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_Y) * Sin(angle)
        set missileDummy = CreateUnit(GetOwningPlayer(caster), 'h0BQ', sx, sy, GetUnitFacing(caster))
        set trig = LaunchMissileDummyByUnit(caster, target, missileDummy, "FortuneEndOnMissileHit", 1200, true, false)
        call SetUnitTimeScale(missileDummy, 4)

        set Table[GetHandleId(caster)].integer[ORACLE_FORTUNE_END_KEY] = level
        set Table[GetHandleId(caster)].real[ORACLE_FORTUNE_END_KEY] = duration
        call SaveBoolean(HY, GetHandleId(trig), 0, true)
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set tm = CreateTimer()
        call TimerStart(tm, .1, false, function OnReflectMissileSlowAnim)
        call SaveUnitHandle(HY, GetHandleId(tm), 0, missileDummy)
        set tm = null
        set missileDummy = null
        set caster = null
        set target = null
        set trig = null
    endfunction

    private function LaunchChannelMissile takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = LoadUnitHandle(HY, GetHandleId(caster), HY_KEY_CHANNEL_TARGET)
        // 持续时间钳制在 [0.75, 3] 秒
        local real duration = RMaxBJ(RMinBJ(GetGameTime() - LoadReal(HY, GetHandleId(caster), HY_KEY_CHANNEL_START), 3), 0.75)

        if target != null then
            set Table[GetHandleId(caster)].real[ORACLE_FORTUNE_END_KEY] = duration
            call LaunchMissileDummyByUnit(caster, target, Table[GetHandleId(caster)].unit[ORACLE_FORTUNE_END_KEY], "FortuneEndOnMissileHit", 1200, true, false)
        endif

        set caster = null
        set target = null
    endfunction

    private function OnChannelMonitor takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SaveReal(HY, GetHandleId(caster), HY_KEY_DEATH_X, GetUnitX(target) * 1.)
            call SaveReal(HY, GetHandleId(caster), HY_KEY_DEATH_Y, GetUnitY(target) * 1.)
        elseif GetTriggerEvalCount(trig) > 200 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEvalCount(trig) == 10 then
            call SetUnitTimeScale(Table[GetHandleId(caster)].unit[ORACLE_FORTUNE_END_KEY], .1)
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function BeginChannel takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit missileDummy
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real angle = RadianBetweenXY(sx, sy, tx, ty)

        set sx = sx + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_X) * Cos(angle)
        set sy = sy + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_Y) * Sin(angle)
        set missileDummy = CreateUnit(GetOwningPlayer(caster), 'h0BQ', sx, sy, GetUnitFacing(caster))
        set Table[GetHandleId(caster)].unit[ORACLE_FORTUNE_END_KEY] = missileDummy
        call SetUnitTimeScale(missileDummy, 1.5)
        set Table[GetHandleId(caster)].integer[ORACLE_FORTUNE_END_KEY] = GetUnitAbilityLevel(caster, GetSpellAbilityId())

        call SaveReal(HY, GetHandleId(caster), HY_KEY_CHANNEL_START, GetGameTime() * 1.)
        call SaveUnitHandle(HY, GetHandleId(caster), HY_KEY_CHANNEL_TARGET, target)
        call DestroyEffect(AddSpecialEffect("war3mapImported\\CleanseTargetArea.mdx", tx, ty))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call TriggerRegisterTimerEvent(trig, 0.05, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnChannelMonitor))
        set target = null
        set trig = null
        set caster = null
        set missileDummy = null
    endfunction

    // 气运之末
    function FortuneEndOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call SaveBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_EFFECT_TRIGGERED, true)
        endif
    endfunction

    function FortuneEndOnEndCast takes nothing returns nothing
        if LoadBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_EFFECT_TRIGGERED) then
            call LaunchChannelMissile()
        endif
    endfunction

    function FortuneEndOnSpellCast takes nothing returns nothing
        call SaveBoolean(HY, GetHandleId(GetTriggerUnit()), HY_KEY_EFFECT_TRIGGERED, false)
        call BeginChannel()
    endfunction

endscope
