scope Warcry

    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_REMAINING_TICKS = 0
        private constant integer HY_KEY_ARMOR_BONUS = 1
    endglobals

    private function IsValidAlly takes nothing returns boolean
        return IsUnitDeath(GetFilterUnit()) == false and not IsUnitWard(GetFilterUnit()) and IsUnitAlly(LoadUnitHandle(OtherHashTable2, 'A2IS', 'cast'), GetOwningPlayer(GetFilterUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and IsUnitIllusion(GetFilterUnit()) == false
    endfunction

    private function OnBuffUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer remaining = LoadInteger(HY, h, HY_KEY_REMAINING_TICKS)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or remaining <= 0 or GetUnitAbilityLevel(owner, 'C025') == 0 then
            call UnitSubStateBonus(owner, LoadInteger(HY, h, HY_KEY_ARMOR_BONUS), UNIT_BONUS_ARMOR)
            call UnitRemoveAbility(owner, 'C025')
            call UnitRemoveAbility(owner, 'D025')
            call FlushChildHashtable(HY, h)
            call RemoveSavedHandle(HY, GetHandleId(owner), 'A2IS')
            call DestroyTrigger(trig)
        else
            call SaveInteger(HY, h, HY_KEY_REMAINING_TICKS, remaining - 1)
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    private function OnEnumApply takes nothing returns nothing
        local unit target = GetEnumUnit()
        local trigger trig
        local integer h
        local integer targetH = GetHandleId(target)
        local integer level = LoadInteger(OtherHashTable2, 'A2IS', 'levl')
        if HaveSavedHandle(HY, targetH, 'A2IS') then
            set trig = LoadTriggerHandle(HY, targetH, 'A2IS')
            set h = GetHandleId(trig)
            call SaveInteger(HY, h, HY_KEY_REMAINING_TICKS, 70)
            call UnitAddStateBonus(target, 5 * level, UNIT_BONUS_ARMOR)
            call SaveInteger(HY, h, HY_KEY_ARMOR_BONUS, LoadInteger(HY, h, HY_KEY_ARMOR_BONUS) + 5 * level)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .1, true)
            call TriggerRegisterDeathEvent(trig, target)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, h, HY_KEY_REMAINING_TICKS, 70)
            call SaveTriggerHandle(HY, targetH, 'A2IS', trig)
            call TriggerAddCondition(trig, Condition(function OnBuffUpdate))
            call UnitAddStateBonus(target, 5 * level, UNIT_BONUS_ARMOR)
            call SaveInteger(HY, h, HY_KEY_ARMOR_BONUS, 5 * level)
            call UnitAddPermanentAbility(target, 'C025')
        endif
        set target = null
        set trig = null
    endfunction

    function WarcryOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(261)
        call SaveUnitHandle(OtherHashTable2, 'A2IS', 'cast', caster)
        call SaveInteger(OtherHashTable2, 'A2IS', 'levl', GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\BattleRoar\\RoarCaster.mdl", caster, "overhead"))
        call GroupEnumUnitsInArea(g, GetWidgetX(caster), GetWidgetY(caster), 900, Condition(function IsValidAlly))
        call ForGroup(g, function OnEnumApply)
        call FlushChildHashtable(OtherHashTable2, 'A2IS')
        call DeallocateGroup(g)
        set g = null
        set caster = null
    endfunction

endscope
