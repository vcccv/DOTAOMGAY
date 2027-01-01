scope InnerVitality

    globals
        private constant integer INNER_VITALITY_ABILITY_ID = 'A0QP'
        private constant integer INNER_VITALITY_REGEN_ABILITY_ID = 'A0QO'
        private constant integer INNER_VITALITY_BUFF_ID = 'B080'

        private constant integer HY_KEY_TICK_COUNT = 0
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
    endglobals

    private function OnHealTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer primaryAttr = GerHeroMainAttributesValue(target)
        local real currentLife = GetWidgetLife(target)
        local real maxLife = GetUnitState(target, UNIT_STATE_MAX_LIFE)
        local real healPerTick
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT) + 1

        if currentLife / maxLife > .4 then
            set healPerTick = (level * 1.) / 4 * .2 * primaryAttr + 2 * level
        else
            set healPerTick = (level * 1. / 4 + .25) * .6 * primaryAttr + 2 * level
        endif
        set healPerTick = healPerTick / 8.

        if tickCount > 16 * 8. or GetUnitAbilityLevel(target, INNER_VITALITY_REGEN_ABILITY_ID) == 0 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call RemoveSavedHandle(HY, GetHandleId(target), INNER_VITALITY_ABILITY_ID)
            call UnitRemoveAbility(target, INNER_VITALITY_REGEN_ABILITY_ID)
            call UnitRemoveAbility(target, INNER_VITALITY_BUFF_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call SetWidgetLife(target, currentLife + healPerTick)
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
        endif

        set target = null
        set t = null
        return false
    endfunction

    function InnerVitalityOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, INNER_VITALITY_ABILITY_ID)
        local trigger t
        local integer h

        if not UnitAlive(target) then
            set target = null
            set caster = null
            return
        endif

        if HaveSavedHandle(HY, GetHandleId(target), INNER_VITALITY_ABILITY_ID) then
            set t = LoadTriggerHandle(HY, GetHandleId(target), INNER_VITALITY_ABILITY_ID)
            set h = GetHandleId(t)
        else
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveTriggerHandle(HY, GetHandleId(target), INNER_VITALITY_ABILITY_ID, t)
            call TriggerRegisterTimerEvent(t, 1 / 8., true)
            call TriggerRegisterDeathEvent(t, target)
            call TriggerAddCondition(t, Condition(function OnHealTick))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        endif
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)
        call UnitAddPermanentAbility(target, INNER_VITALITY_REGEN_ABILITY_ID)
        call SetUnitAbilityLevel(target, INNER_VITALITY_REGEN_ABILITY_ID, level)

        set target = null
        set caster = null
        set t = null
    endfunction

endscope
