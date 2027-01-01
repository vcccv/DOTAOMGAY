scope SpiritForm

    //***************************************************************************
    //*
    //*  灵魂形态 / 致盲之光 / 召回
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SPIRIT_FORM = GetHeroSKillIndexBySlot(HERO_INDEX_EZALOR, 4)
        constant integer SPIRIT_FORM_BLINDING_LIGHT_ABILITY_ID = 'A11X'
        constant integer SPIRIT_FORM_RECALL_ABILITY_ID = 'A10U'

        private unit RecallBestTarget
        private real RecallBestDist
        private real RecallTargetX
        private real RecallTargetY
        private integer BlindingLightLevel = 0
        private real BlindingLightCenterX
        private real BlindingLightCenterY

        private constant integer HY_KEY_FORM_OWNER = 0
        private constant integer HY_KEY_FORM_AURA_DUMMY = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_GROUP = 22
        private constant integer HY_KEY_PLAYER = 54
        private constant integer HY_KEY_LEVEL = 59
        private constant integer HY_KEY_CASTER_FX = 175
        private constant integer HY_KEY_TARGET_FX = 176
        private constant integer HY_KEY_CENTER_X = 189
        private constant integer HY_KEY_CENTER_Y = 190
    endglobals

    //***************************************************************************
    //*  灵魂形态本体
    //***************************************************************************
    private function SpiritFormVisualOnTick takes nothing returns nothing
        local integer h = GetHandleId(GetExpiredTimer())
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_FORM_OWNER)
        local unit auraDummy = LoadUnitHandle(HY, h, HY_KEY_FORM_AURA_DUMMY)

        if IsUnitInSpiritForm(owner) and UnitAlive(owner) and GetWidgetLife(owner) > 0 and IsUnitHidden(owner) == false then
            if IsUnitHidden(auraDummy) then
                call ShowUnit(auraDummy, true)
                call UnitRemoveAbility(auraDummy, 'Aloc')
                call UnitAddAbility(auraDummy, 'Aloc')
            endif
            call SetUnitPosition(auraDummy, GetUnitX(owner), GetUnitY(owner))
        else
            if IsUnitHidden(auraDummy) == false then
                call ShowUnit(auraDummy, false)
            endif
        endif

        set owner = null
        set auraDummy = null
    endfunction

    private function CreateSpiritFormVisual takes unit owner returns nothing
        local unit auraDummy = CreateUnit(GetOwningPlayer(owner), 'hSPR', GetUnitX(owner), GetUnitY(owner), 0)
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)

        call TimerStart(t, 0.25, true, function SpiritFormVisualOnTick)
        call SaveUnitHandle(HY, h, HY_KEY_FORM_OWNER, owner)
        call SaveUnitHandle(HY, h, HY_KEY_FORM_AURA_DUMMY, auraDummy)
        call SaveBoolean(ObjectHashTable, GetHandleId(owner), 'SPRT', true)

        set t = null
        set auraDummy = null
    endfunction

    function SpiritFormOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'QM01')
        local player ownerPlayer = GetOwningPlayer(caster)
        local boolean enteringForm = not IsUnitInSpiritForm(caster)

        call SetPlayerAbilityAvailable(ownerPlayer, SPIRIT_FORM_BLINDING_LIGHT_ABILITY_ID, enteringForm)
        call SetPlayerAbilityAvailable(ownerPlayer, SPIRIT_FORM_RECALL_ABILITY_ID, enteringForm)
        call SetUnitAbilityLevel(caster, SPIRIT_FORM_BLINDING_LIGHT_ABILITY_ID, level)
        call SetUnitAbilityLevel(caster, SPIRIT_FORM_RECALL_ABILITY_ID, level)
        if enteringForm then
            if LoadBoolean(ObjectHashTable, GetHandleId(caster), 'SPRT') != true then
                call CreateSpiritFormVisual(caster)
            endif
        endif

        set caster = null
        set ownerPlayer = null
    endfunction

    //***************************************************************************
    //*  致盲之光
    //***************************************************************************
    private function BlindingLightKnockbackEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real angle = Atan2(y - BlindingLightCenterY, x - BlindingLightCenterX)

        set x = CoordinateX50(x + 40 * Cos(angle))
        set y = CoordinateY50(y + 40 * Sin(angle))
        call KillTreeByCircle(x, y, 150)
        call SetUnitX(target, x)
        call SetUnitY(target, y)

        set target = null
    endfunction

    private function BlindingLightApplyMissEnumUnit takes nothing returns nothing
        call UnitAddAbilityToTimed(GetEnumUnit(), 'A3PZ', 1, 3 + BlindingLightLevel, 'B09K')
    endfunction

    private function BlindingLightKnockbackOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local player ownerPlayer = LoadPlayerHandle(HY, h, HY_KEY_PLAYER)
        local real cx = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real cy = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g = LoadGroupHandle(HY, h, HY_KEY_GROUP)
        local integer count = GetTriggerEvalCount(t)

        set BlindingLightCenterX = cx
        set BlindingLightCenterY = cy
        call ForGroup(g, function BlindingLightKnockbackEnumUnit)
        if count == 10 then
            set BlindingLightLevel = level
            set TempPlayer = ownerPlayer
            call ForGroup(g, function BlindingLightApplyMissEnumUnit)
            call DeallocateGroup(g)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set ownerPlayer = null
        set g = null
        return false
    endfunction

    private function BlindingLightOnDelayExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local player ownerPlayer = LoadPlayerHandle(HY, h, HY_KEY_PLAYER)
        local real cx = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real cy = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g = LoadGroupHandle(HY, h, HY_KEY_GROUP)

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, 0.04, true)
        call TriggerAddCondition(t, Condition(function BlindingLightKnockbackOnTick))
        call SavePlayerHandle(HY, h, HY_KEY_PLAYER, ownerPlayer)
        call SaveReal(HY, h, HY_KEY_CENTER_X, cx * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, cy * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_GROUP, g)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)

        set t = null
        set ownerPlayer = null
        set g = null
        return false
    endfunction

    function SpiritFormBlindingLightOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local group g = AllocationGroup(210)
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()

        call KillUnit(CreateUnit(GetOwningPlayer(caster), 'h06P', tx, ty, 0))
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, tx, ty, 675, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        call TriggerRegisterTimerEvent(t, 0.4, false)
        call TriggerAddCondition(t, Condition(function BlindingLightOnDelayExpire))
        call SavePlayerHandle(HY, h, HY_KEY_PLAYER, GetOwningPlayer(caster))
        call SaveReal(HY, h, HY_KEY_CENTER_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, ty * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_GROUP, g)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call EnableAttackEffectByTime(I, 8)

        set t = null
        set g = null
        set caster = null
    endfunction

    //***************************************************************************
    //*  召回
    //***************************************************************************
    function SpiritFormRecallOnSpellCast takes nothing returns nothing
        if GetSpellTargetUnit() != null and LoadBoolean(HY, GetHandleId(GetOwningPlayer(GetSpellTargetUnit())), 139) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetSpellTargetUnit()), "该玩家已禁用来自盟友的帮助。")
        endif
    endfunction

    private function SpiritFormRecallOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real cx
        local real cy
        local real tx
        local real ty

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() == EVENT_UNIT_DAMAGED and GetEventDamage() > 2 and IsPlayerValid(GetOwningPlayer(GetEventDamageSource()))) then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CASTER_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TARGET_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() != EVENT_UNIT_DAMAGED and GetTriggerEventId() != EVENT_WIDGET_DEATH then
            set cx = GetUnitX(caster)
            set cy = GetUnitY(caster)
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", cx, cy))
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTarget.mdl", tx, ty))
            call StartTimedUnitFlag(target, 4410, 1)
            call SetUnitPosition(target, GetUnitX(caster), GetUnitY(caster))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CASTER_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TARGET_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function FindNearestRecallAllyEnum takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        local real dist = GetDistanceBetween(GetUnitX(candidate), GetUnitY(candidate), RecallTargetX, RecallTargetY)

        if dist < RecallBestDist and LoadBoolean(HY, GetHandleId(GetOwningPlayer(candidate)), 139) == false then
            set RecallBestTarget = candidate
            set RecallBestDist = dist
        endif

        set candidate = null
    endfunction

    function SpiritFormReCallOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local trigger t = null
        local integer h
        local group g = null
        local integer level = GetUnitAbilityLevel(caster, SPIRIT_FORM_RECALL_ABILITY_ID)

        if target == null then
            set RecallBestTarget = null
            set RecallBestDist = 999999
            set RecallTargetX = GetSpellTargetX()
            set RecallTargetY = GetSpellTargetY()
            set TempUnit = caster
            set g = AllocationGroup(208)
            call GroupEnumUnitsInRange(g, 0, 0, 9999, Condition(function D4X))
            call GroupRemoveUnit(g, caster)
            call ForGroup(g, function FindNearestRecallAllyEnum)
            call DeallocateGroup(g)
            set target = RecallBestTarget
            set g = null
        endif

        if target != null then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterDeathEvent(t, target)
            call TriggerRegisterDeathEvent(t, caster)
            call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
            call TriggerRegisterTimerEvent(t, 6 - level, false)
            call TriggerAddCondition(t, Condition(function SpiritFormRecallOnEvent))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveEffectHandle(HY, h, HY_KEY_CASTER_FX, AddSpecialEffectTarget("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl", caster, "origin"))
            call SaveEffectHandle(HY, h, HY_KEY_TARGET_FX, AddSpecialEffectTarget("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl", target, "origin"))
        endif

        set target = null
        set caster = null
        set t = null
    endfunction

endscope
