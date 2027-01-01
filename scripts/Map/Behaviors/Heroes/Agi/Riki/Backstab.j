scope Backstab

    globals
        private constant integer BACKSTAB_ABILITY_ID = 'A0DZ'
        private constant integer HT_KEY_BACKSTAB = 'BACK'

        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_TARGET = 1
    endglobals

    private function OnDamageTrigger takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer bonusDamage = LoadInteger(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == attacker and SpellDamageCount < 1 and GetEventDamage() > 0 then
                call SaveInteger(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB, 0)
                call RemoveSavedHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", target, "chest"))
                call UnitDamageTargetEx(attacker, target, 2, bonusDamage)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB)
        endif

        set t = null
        set attacker = null
        set target = null
        return false
    endfunction

    private function EvaluateBackstab takes unit attacker, unit target returns nothing
        local integer level = GetUnitAbilityLevel(attacker, BACKSTAB_ABILITY_ID)
        local real angleDiff
        local real multiplier
        local integer bonusDamage
        local trigger trig
        local integer h
        local integer statValue
        local integer primaryAttr

        if level == 0 or IsUnitBroken(attacker) then
            return
        endif
        set angleDiff = RAbsBJ(GetUnitFacing(attacker) - GetUnitFacing(target))
        if angleDiff > 180 then
            set angleDiff = 360 - angleDiff
        endif
        if LoadInteger(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB) > 0 then
            call SaveInteger(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB, 0)
        endif
        if LoadTriggerHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB) != null then
            call FlushChildHashtable(HY, GetHandleId(LoadTriggerHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB)))
            call DestroyTrigger(LoadTriggerHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB))
        endif
        if IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and IsUnitIllusion(attacker) == false and angleDiff <= 105 then
            set multiplier = .25 * (level + 1)
            set primaryAttr = GetHeroMainAttributesType(attacker)
            if primaryAttr == HERO_ATTRIBUTE_INT then
                set statValue = GetHeroInt(attacker, true)
            elseif primaryAttr == HERO_ATTRIBUTE_AGI then
                set statValue = GetHeroAgi(attacker, true)
            elseif primaryAttr == HERO_ATTRIBUTE_STR then
                set statValue = GetHeroStr(attacker, true)
            endif
            set bonusDamage = R2I(statValue * multiplier)
            call SaveInteger(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB, bonusDamage)
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call TriggerRegisterTimerEvent(trig, 5, false)
            call TriggerRegisterDeathEvent(trig, attacker)
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerAddCondition(trig, Condition(function OnDamageTrigger))
            call SaveTriggerHandle(ObjectHashTable, GetHandleId(attacker), HT_KEY_BACKSTAB, trig)
            set trig = null
        endif
    endfunction

    function BackstabOnAttack takes nothing returns nothing
        call EvaluateBackstab(DESource, DETarget)
    endfunction

    function BackstabOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("BackstabOnAttack", -1)
    endfunction

endscope
