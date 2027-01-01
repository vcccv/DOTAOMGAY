scope Decay

    globals
        private constant integer DECAY_ABILITY_ID = 'A15S'
        private constant integer DECAY_UPGRADED_ABILITY_ID = 'A3JX'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_STR_STEAL = 29
        private constant integer HY_KEY_CASTER_RESTORED = 276
        private constant integer HY_KEY_TARGET_RESTORED = 277

        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function OnStrBuffEnd takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer strAmount = LoadInteger(HY, h, HY_KEY_STR_STEAL)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            if LoadBoolean(HY, h, HY_KEY_CASTER_RESTORED) == false and GetTriggerUnit() == caster then
                call SaveBoolean(HY, h, HY_KEY_CASTER_RESTORED, true)
                call SetHeroStr(caster, GetHeroStr(caster, false) - strAmount, true)
                call SaveInteger(OtherHashTable, GetHandleId(caster), 30, LoadInteger(OtherHashTable, GetHandleId(caster), 30) - strAmount)
            elseif LoadBoolean(HY, h, HY_KEY_TARGET_RESTORED) == false and GetTriggerUnit() == target then
                call SaveBoolean(HY, h, HY_KEY_TARGET_RESTORED, true)
                call SetHeroStr(target, GetHeroStr(target, false) + strAmount, true)
            endif
        else
            if LoadBoolean(HY, h, HY_KEY_CASTER_RESTORED) == false then
                call SaveBoolean(HY, h, HY_KEY_CASTER_RESTORED, true)
                call SetHeroStr(caster, GetHeroStr(caster, false) - strAmount, true)
                call SaveInteger(OtherHashTable, GetHandleId(caster), 30, LoadInteger(OtherHashTable, GetHandleId(caster), 30) - strAmount)
            endif
            if LoadBoolean(HY, h, HY_KEY_TARGET_RESTORED) == false then
                call SaveBoolean(HY, h, HY_KEY_TARGET_RESTORED, true)
                call SetHeroStr(target, GetHeroStr(target, false) + strAmount, true)
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnEnumDecayTarget takes nothing returns nothing
        local unit caster = enumCaster
        local unit target = GetEnumUnit()
        local integer stolenStr
        local integer level = enumLevel
        local trigger t
        local integer h
        local integer maxSteal = 4

        if GetUnitAbilityLevel(caster, DECAY_UPGRADED_ABILITY_ID) > 0 then
            set maxSteal = 8
        endif
        if IsUnitType(target, UNIT_TYPE_HERO) then
            set stolenStr = IMinBJ(GetHeroStr(target, false) - 1, maxSteal)
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SetHeroStr(caster, GetHeroStr(caster, false) + stolenStr, true)
            call SaveInteger(OtherHashTable, GetHandleId(caster), 30, LoadInteger(OtherHashTable, GetHandleId(caster), 30) + stolenStr)
            call SetHeroStr(target, GetHeroStr(target, false) - stolenStr, true)
            call TriggerRegisterTimerEvent(t, 30, false)
            call TriggerRegisterDeathEvent(t, caster)
            call TriggerRegisterDeathEvent(t, target)
            call TriggerAddCondition(t, Condition(function OnStrBuffEnd))
            call SaveBoolean(HY, h, HY_KEY_CASTER_RESTORED, false)
            call SaveBoolean(HY, h, HY_KEY_TARGET_RESTORED, false)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, h, HY_KEY_STR_STEAL, stolenStr)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl", caster, "origin"))
        endif
        call UnitDamageTargetEx(caster, target, 1, 40 * level - 20)

        set caster = null
        set target = null
        set t = null
    endfunction

    function DecayOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local group g = AllocationGroup(320)
        local integer level = GetUnitAbilityLevel(caster, DECAY_ABILITY_ID) + GetUnitAbilityLevel(caster, DECAY_UPGRADED_ABILITY_ID)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'h07J', x, y, 0)

        call DestroyEffect(AddSpecialEffect("effects\\DecayGreen_Groundonly_1.mdx", x, y))
        if IsUnitType(caster, UNIT_TYPE_HERO) == false then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set TempUnit = caster
        set enumCaster = caster
        set enumLevel = level
        call GroupEnumUnitsInArea(g, x, y, 325, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        call ForGroup(g, function OnEnumDecayTarget)
        call StartTimedUnitFlag(caster, 'AFRZ', .03)
        call DeallocateGroup(g)
        call KillUnit(dummy)

        set enumCaster = null
        set caster = null
        set g = null
        set dummy = null
    endfunction

endscope
