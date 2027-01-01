scope CurseOfTheSilent

    globals
        private constant integer CURSE_ABILITY_ID = 'A14L'
        private constant integer CURSE_DEBUFF_ABILITY_ID = 'A1PS'
        private constant integer CURSE_DEBUFF_BUFF_ID = 'B0CQ'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TICK_COUNT = 34

        private integer enumLevel = 0
    endglobals

    private function IsCurseDispellingSpell takes integer abilityId returns boolean
        return LNX(abilityId) == false and IsNotItemAbility(abilityId)
    endfunction

    private function OnCurseTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer tickCount = LoadInteger(HY, h, HY_KEY_TICK_COUNT)

        if GetTriggerEventId() != EVENT_WIDGET_DEATH and GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT and tickCount < 6 then
            set tickCount = tickCount + 1
            call SaveInteger(HY, h, HY_KEY_TICK_COUNT, tickCount)
            call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) - 8 * level)
            call UnitDamageTargetEx(caster, target, 1, 5 + 15 * level)
        endif
        if tickCount >= 6 or GetUnitAbilityLevel(target, CURSE_DEBUFF_ABILITY_ID) == 0 or GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and IsCurseDispellingSpell(GetSpellAbilityId())) then
            call UnitRemoveAbility(target, CURSE_DEBUFF_ABILITY_ID)
            call UnitRemoveAbility(target, CURSE_DEBUFF_BUFF_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnEnumApplyCurse takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetEnumUnit()
        local integer level = enumLevel
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call UnitAddPermanentAbility(target, CURSE_DEBUFF_ABILITY_ID)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerAddCondition(t, Condition(function OnCurseTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_TICK_COUNT, 0)

        set caster = null
        set target = null
        set t = null
    endfunction

    function CurseOfTheSilentApplyToGroup takes group targetGroup, integer level returns nothing
        set enumLevel = level
        call ForGroup(targetGroup, function OnEnumApplyCurse)
    endfunction

    private function IsValidCurseTarget takes nothing returns boolean
        return IsUnitMagicImmune(GetFilterUnit()) == false and IsUnitIdType(GetUnitTypeId(GetFilterUnit()), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and RFX(GetFilterUnit()) == false and IsAliveNotStrucNotWard(GetFilterUnit()) and IsNotAncientOrBear(GetFilterUnit())
    endfunction

    function CurseOfTheSilentOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(255)

        set TempUnit = GetTriggerUnit()
        call GroupEnumUnitsInArea(g, GetSpellTargetX(), GetSpellTargetY(), 350, Condition(function IsValidCurseTarget))
        call CurseOfTheSilentApplyToGroup(g, GetUnitAbilityLevel(TempUnit, CURSE_ABILITY_ID))
        call CreateTimedPointEffect("war3mapImported\\CotS.mdx", GetSpellTargetX(), GetSpellTargetY(), 5)
        call DeallocateGroup(g)

        set g = null
    endfunction

endscope
