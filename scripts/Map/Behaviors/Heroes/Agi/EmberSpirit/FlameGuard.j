scope FlameGuard

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_EFFECT = 32

        private unit s_caster = null
        private integer s_level = 0
    endglobals

    private function OnEnumTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\ImmolationRed\\ImmolationRedDamage.mdl", target, "chest"))
        call UnitDamageTargetEx(s_caster, target, 1, (20 + 10 * s_level) / 5)
        set target = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group enumGroup
        if (GetUnitAbilityLevel(caster, 'B0FP') == 0 and GetUnitAbilityLevel(caster, 'B0FQ') == 0) or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A2HS') then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call UnitRemoveAbility(caster, 'A2H7')
            call UnitRemoveAbility(caster, 'B0FO')
            call UnitRemoveAbility(caster, 'A2IX')
            call UnitRemoveAbility(caster, 'A2IW')
            call UnitRemoveAbility(caster, 'A2IV')
            call UnitRemoveAbility(caster, 'A2IY')
        else
            set TempUnit = caster
            set s_caster = caster
            set s_level = level
            set enumGroup = AllocationGroup(464)
            call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 400, Condition(function FilterLivingEnemyNotMagicImmune))
            call ForGroup(enumGroup, function OnEnumTarget)
            call DeallocateGroup(enumGroup)
        endif
        set enumGroup = null
        set trig = null
        set caster = null
        return false
    endfunction

    function FlameGuardOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        local integer level = GetUnitAbilityLevel(caster, 'A2HS')
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call UnitAddAbility(dummy, 'A2H5')
        call SetUnitAbilityLevel(dummy, 'A2H5', level)
        call IssueTargetOrderById(dummy, 852186, caster)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\FlameGuard.mdx", caster, "origin"))
        set caster = null
        set dummy = null
        set trig = null
    endfunction

endscope
