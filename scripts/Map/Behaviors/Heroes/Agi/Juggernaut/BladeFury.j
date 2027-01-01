scope BladeFury

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_EFFECT = 32

        private unit s_caster = null
        private integer s_level = 0
    endglobals

    private function OnEnumTarget takes nothing returns nothing
        call UnitDamageTargetEx(s_caster, GetEnumUnit(), 8, (55. + 25. * s_level) * .25)
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer count = GetTriggerEvalCount(trig)
        local group enumGroup
        if count == 16 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set TempUnit = caster
            set s_caster = caster
            set s_level = LoadInteger(HY, h, HY_KEY_LEVEL)
            set enumGroup = AllocationGroup(207)
            call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 250, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(enumGroup, function OnEnumTarget)
            call DeallocateGroup(enumGroup)
            set enumGroup = null
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function BladeFuryOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .25, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A05G'))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        if GetUnitTypeId(caster) != 'Nbbc' and GetUnitTypeId(caster) != 'Opgh' then
            call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\SpinFX2.mdx", caster, "origin"))
        endif
        call TriggerEvaluate(trig)
        // 4252 为全局共享剑刃风暴状态键
        call StartTimedUnitFlag(caster, 4252, 4)
        call UnitDispelBuffs(caster, false)
        call UnitDispelDisarmBuff(caster)
        set trig = null
        set caster = null
    endfunction

endscope
