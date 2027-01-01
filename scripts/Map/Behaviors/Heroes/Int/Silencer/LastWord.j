scope LastWord

    globals
        private constant integer SILENCE_ONLY_DUMMY_ABILITY_ID = 'A0LS'
        private constant integer SILENCE_DISARM_DUMMY_ABILITY_ID = 'Z051'

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_DUMMY = 2
        private constant integer HY_KEY_LEVEL = 3
        private constant integer HY_KEY_FX = 4
        private constant integer HY_KEY_START_TIME = 5
    endglobals

    private function OnLastWordEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit visionDummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local unit debuffDummy
        local eventid ev = GetTriggerEventId()
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer abilityId

        if ev == EVENT_UNIT_SPELL_EFFECT then
            set abilityId = GetSpellAbilityId()
            if IsNotItemAbility(abilityId) and LNX(abilityId) == false and IsAutocastOrb(abilityId) == false and X5R(abilityId) == false then
                call UnitDamageTargetEx(caster, target, 1, level * 50 + 100)
                call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\LastWordDamageSpell.mdx", target, "overhead"))
                set debuffDummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
                call UnitAddAbility(debuffDummy, SILENCE_ONLY_DUMMY_ABILITY_ID)
                call SetUnitAbilityLevel(debuffDummy, SILENCE_ONLY_DUMMY_ABILITY_ID, level)
                call IssueTargetOrderById(debuffDummy, 852585, target)
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
                call RemoveUnit(visionDummy)
                call DestroyTrigger(t)
                call FlushChildHashtable(HY, h)
            endif
        elseif ev == EVENT_WIDGET_DEATH then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call RemoveUnit(visionDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif LoadReal(HY, h, HY_KEY_START_TIME) + 5 <= GetGameTime() then
            call UnitDamageTargetEx(caster, target, 1, level * 50 + 100)
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\LastWordDamageSpell.mdx", target, "overhead"))
            set debuffDummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddAbility(debuffDummy, SILENCE_DISARM_DUMMY_ABILITY_ID)
            call SetUnitAbilityLevel(debuffDummy, SILENCE_DISARM_DUMMY_ABILITY_ID, level)
            call IssueTargetOrderById(debuffDummy, 852585, target)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call RemoveUnit(visionDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call SetUnitX(visionDummy, GetUnitX(target))
            call SetUnitY(visionDummy, GetUnitY(target))
        endif

        set t = null
        set visionDummy = null
        set target = null
        set caster = null
        set debuffDummy = null
        set ev = null
        return false
    endfunction

    function LastWordOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local unit visionDummy = CreateUnit(GetOwningPlayer(caster), 'o019', GetUnitX(target), GetUnitY(target), 0)
        local real startTime = GetGameTime()

        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_SPELL_EFFECT)
        call TriggerRegisterTimerEvent(t, .1, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function OnLastWordEvent))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, visionDummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("war3mapImported\\LastWordDebuff_6.mdx", target, "overhead"))
        call SaveReal(HY, h, HY_KEY_START_TIME, startTime)

        set t = null
        set caster = null
        set target = null
        set visionDummy = null
    endfunction

endscope
