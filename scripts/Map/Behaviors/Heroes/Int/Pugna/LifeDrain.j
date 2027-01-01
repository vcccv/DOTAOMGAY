scope LifeDrain

    globals
        constant integer SKILL_INDEX_LIFE_DRAIN = GetHeroSKillIndexBySlot(HERO_INDEX_PUGNA, 4)

        private constant integer LIFE_DRAIN_ABILITY_ID = 'A0CC'
        private constant integer LIFE_DRAIN_UPGRADED_ABILITY_ID = 'A02Z'
        private constant integer LIFE_DRAIN_BUFF_ID = 'Bdcl'

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_HAS_SCEPTER = 0
        private constant integer HY_KEY_TARGET = 1
    endglobals

    private function OnDrainTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        local real drainAmount = 0

        if GetUnitAbilityLevel(caster, LIFE_DRAIN_BUFF_ID) == 0 or (GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST and (GetSpellAbilityId() == LIFE_DRAIN_ABILITY_ID or GetSpellAbilityId() == LIFE_DRAIN_UPGRADED_ABILITY_ID)) then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            if hasScepter then
                set drainAmount = 30 + 15 * level
            else
                set drainAmount = 20 + 10 * level
            endif
            if GetWidgetLife(caster) + drainAmount >= GetUnitState(caster, UNIT_STATE_MAX_LIFE) then
                call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + drainAmount)
            endif
        endif

        set caster = null
        set target = null
        set t = null
        return false
    endfunction

    function LifeDrainOnSpellEffect takes nothing returns nothing
        local unit caster
        local unit target
        local trigger t
        local integer h
        local boolean hasScepter

        if IsUnitType(GetSpellTargetUnit(), UNIT_TYPE_HERO) then
            set hasScepter = GetSpellAbilityId() == LIFE_DRAIN_UPGRADED_ABILITY_ID
            set t = CreateTrigger()
            set h = GetHandleId(t)
            set target = GetSpellTargetUnit()
            set caster = GetTriggerUnit()
            call TriggerRegisterTimerEvent(t, .25, true)
            call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_ENDCAST)
            call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
            call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call TriggerAddCondition(t, Condition(function OnDrainTick))
        endif

        set t = null
        set target = null
        set caster = null
    endfunction

    // Area = 最远汲取距离（适配以太之镜，迁自原未引入的 Int/Pugna.j）
    function PugnaLifeDrainOnSpellChannel takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real value = GetAbilityRealLevelFieldById(GetSpellAbilityId(), level, ABILITY_LEVEL_DEF_DATA_AREA)
        call SetAbilityRealLevelField(GetSpellAbility(), level, ABILITY_LEVEL_DEF_DATA_AREA, value + GetUnitCastRangeBonus(caster))
        set caster = null
    endfunction

endscope
