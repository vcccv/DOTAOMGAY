scope IonShell

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FX = 31
        private constant integer HY_KEY_TICKS = 34

        private unit enumCaster
        private real enumDamage
    endglobals

    private function OnEnumDamage takes nothing returns nothing
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumDamage)
    endfunction

    private function OnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group g
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        if ticks > 250 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call WHV(target, 'D001')
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A0QG' and GetSpellTargetUnit() == target then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if ticks == 1 then
                call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
            endif
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            set g = AllocationGroup(315)
            set TempUnit = caster
            set enumCaster = caster
            set enumDamage = 1. + 2. * LoadInteger(HY, h, HY_KEY_LEVEL)
            call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 250, Condition(function FilterLivingEnemyNotMagicImmune))
            call GroupRemoveUnit(g, target)
            call ForGroup(g, function OnEnumDamage)
            call DeallocateGroup(g)
            set target = null
        endif
        set trig = null
        set caster = null
        set g = null
        return false
    endfunction

    function IonShellOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call UnitAddAbilityLevel1ToTimed(target, 'C001', 'D001', 0)
        call PlaySoundAtPosition(snd_IonShell, GetUnitX(GetSpellTargetUnit()), GetUnitY(GetSpellTargetUnit()))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("war3mapImported\\NewSoulArmor.mdx", GetSpellTargetUnit(), "chest"))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnTick))
        set caster = null
        set trig = null
        set target = null
    endfunction

endscope
