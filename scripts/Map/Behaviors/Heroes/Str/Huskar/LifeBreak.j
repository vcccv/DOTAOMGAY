scope LifeBreak

    globals
        private constant integer LIFE_BREAK_UPGRADED_ABILITY_ID = 'A1B3'
        private constant integer LIFE_BREAK_SLOW_ABILITY_ID = 'A334'
        private constant integer LIFE_BREAK_SLOW_BUFF_ID = 'B083'
        private constant integer LIFE_BREAK_IMMUNE_ABILITY_ID = 'A0ST'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_ABILITY_ID = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24
        private constant integer HY_KEY_RIGHT_FX = 175
        private constant integer HY_KEY_LEFT_FX = 176
    endglobals

    private function OnImpact takes unit caster, unit target, integer level, boolean hasScepter returns nothing
        local real selfDamageRatio = .35
        local real targetDamageRatio = .35

        call CNX(target, LIFE_BREAK_SLOW_ABILITY_ID, level, 3 + level, LIFE_BREAK_SLOW_BUFF_ID)
        if hasScepter then
            set targetDamageRatio = .65
        endif
        call UnitDamageTargetEx(caster, caster, 1, GetWidgetLife(caster) * selfDamageRatio)
        call UnitDamageTargetEx(caster, target, 1, GetWidgetLife(target) * targetDamageRatio)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", caster, "chest"))
        call DestroyEffect(AddSpecialEffectTarget("effects\\LifeBreak.mdx", target, "chest"))
    endfunction

    private function OnLeapTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real lastX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real lastY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real nextX
        local real nextY
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real angle = Atan2(ty - sy, tx - sx)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local boolean hasScepter = LoadInteger(HY, h, HY_KEY_ABILITY_ID) == LIFE_BREAK_UPGRADED_ABILITY_ID

        call SetUnitAnimationByIndex(caster, LoadInteger(ObjectHashTable, GetUnitTypeId(caster), 'A1P8'))
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetDistanceBetween(lastX, lastY, tx, ty) > 1400 or C5X(caster) then
            call SetUnitPathing(caster, true)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_RIGHT_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_LEFT_FX))
            call UnitRemoveAbility(caster, LIFE_BREAK_IMMUNE_ABILITY_ID)
            call SetUnitTimeScale(caster, 1.)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetDistanceBetween(sx, sy, tx, ty) < 125 then
            call SetUnitPathing(caster, true)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_RIGHT_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_LEFT_FX))
            call UnitRemoveAbility(caster, LIFE_BREAK_IMMUNE_ABILITY_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call SetUnitTimeScale(caster, 1.)
            if target != null and IsUnitDeath(target) == false then
                call IssueTargetOrderById(caster, 851983, target)
                call OnImpact(caster, target, level, hasScepter)
            endif
        else
            call SetUnitPathing(caster, false)
            set lastX = tx
            set lastY = ty
            call SaveReal(HY, h, HY_KEY_LAST_X, lastX * 1.)
            call SaveReal(HY, h, HY_KEY_LAST_Y, lastY * 1.)
            set nextX = sx + 15 * Cos(angle)
            set nextY = sy + 15 * Sin(angle)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitPosition(caster, nextX, nextY)
            call SetUnitFacing(caster, angle * bj_RADTODEG)
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function StartLifeBreak takes unit caster, unit target, integer abilityId, integer level returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, .015, true)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerAddCondition(t, Condition(function OnLeapTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_ABILITY_ID, abilityId)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target) * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_RIGHT_FX, AddSpecialEffectTarget("war3mapImported\\LifeBreakCharge.mdx", caster, "hand right alternate"))
        call SaveEffectHandle(HY, h, HY_KEY_LEFT_FX, AddSpecialEffectTarget("war3mapImported\\LifeBreakCharge.mdx", caster, "hand left alternate"))
        call SetUnitPathing(caster, false)
        call UnitAddPermanentAbility(caster, LIFE_BREAK_IMMUNE_ABILITY_ID)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), LIFE_BREAK_IMMUNE_ABILITY_ID, false)
        call SetUnitAnimationByIndex(caster, LoadInteger(ObjectHashTable, GetUnitTypeId(caster), 'A1P8'))
        call UnitDispelBuffs(caster, false)
        call UnitDispelDisarmBuff(caster)
        call SetUnitTimeScale(caster, 3.)

        set t = null
    endfunction

    private function OnStartTimer takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, 0)
        local unit target = LoadUnitHandle(HY, h, 1)
        local integer abilityId = LoadInteger(HY, h, 0)
        local integer level = LoadInteger(HY, h, 1)

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        call StartLifeBreak(caster, target, abilityId, level)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set t = null
        set caster = null
        set target = null
    endfunction

    function LifeBreakOnSpellEffect takes nothing returns nothing
        local timer t
        local integer h

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, 0, GetTriggerUnit())
            call SaveUnitHandle(HY, h, 1, GetSpellTargetUnit())
            call SaveInteger(HY, h, 0, GetSpellAbilityId())
            call SaveInteger(HY, h, 1, GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()))
            call TimerStart(t, 0, false, function OnStartTimer)
            set t = null
        endif
    endfunction

endscope
