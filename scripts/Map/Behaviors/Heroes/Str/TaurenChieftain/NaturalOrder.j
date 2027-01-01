
scope NaturalOrder

    globals
        constant integer SKILL_INDEX_NATURAL_ORDER = GetHeroSKillIndexBySlot(HERO_INDEX_TAUREN_CHIEFTAIN, 3)

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_AURA_TRIG = 338
        private constant integer HY_KEY_AURA_INIT = 339
        private constant integer HY_KEY_AFFECTED_GROUP = 340

        private integer enumAuraLevel = 0
    endglobals

    private function OnRemoveAuraDebuff takes nothing returns nothing
        local unit target = GetEnumUnit()
        if DVX(target) then
            set target = null
            return
        endif
        if GetUnitAbilityLevel(target, 'A1CA') > 0 then
            call UnitRemoveAbility(target, 'A1CA')
            call UnitRemoveAbility(target, 'B0BP')
        endif
        if GetUnitAbilityLevel(target, 'A1C9') > 0 then
            call UnitRemoveAbility(target, 'A1C9')
            call UnitRemoveAbility(target, 'B0BP')
        endif
        if GetUnitAbilityLevel(target, 'A1CB') > 0 then
            call UnitRemoveAbility(target, 'A1CB')
            call UnitRemoveAbility(target, 'B0BP')
        endif
        if GetUnitAbilityLevel(target, 'A1CC') > 0 then
            call UnitRemoveAbility(target, 'A1CC')
            call UnitRemoveAbility(target, 'B0BP')
        endif
        call KRX(target, 0)
        set target = null
    endfunction

    private function OnApplyAuraDebuff takes nothing returns nothing
        local unit target = GetEnumUnit()
        if DVX(target) then
            set target = null
            return
        endif
        if enumAuraLevel == 1 then
            if GetUnitAbilityLevel(target, 'A1CA') == 0 then
                call UnitAddPermanentAbility(target, 'A1CA')
            endif
        elseif enumAuraLevel == 2 then
            if GetUnitAbilityLevel(target, 'A1C9') == 0 then
                call UnitAddPermanentAbility(target, 'A1C9')
            endif
        elseif enumAuraLevel == 3 then
            if GetUnitAbilityLevel(target, 'A1CB') == 0 then
                call UnitAddPermanentAbility(target, 'A1CB')
            endif
        elseif enumAuraLevel == 4 then
            if GetUnitAbilityLevel(target, 'A1CC') == 0 then
                call UnitAddPermanentAbility(target, 'A1CC')
            endif
        endif
        if IsUnitType(target, UNIT_TYPE_HERO) then
            call KRX(target, R2I((I2R(GetHeroAgi(target, true)) / 7) * ((enumAuraLevel * 20 + 20) / 100.)))
        endif
        set target = null
    endfunction

    private function OnAuraTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local group prevGroup = LoadGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP)
        local real x = GetUnitX(owner)
        local real y = GetUnitY(owner)
        local group curGroup = AllocationGroup(268)
        local group spiritGroup = null
        local unit spirit = LoadUnitHandle(ObjectHashTable, GetHandleId(owner), 'A1A8')
        if owner == null then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call DeallocateGroup(prevGroup)
            call DeallocateGroup(curGroup)
            set curGroup = null
            set prevGroup = null
            set trig = null
            return false
        endif
        set TempUnit = owner
        set enumAuraLevel = GetUnitAbilityLevel(owner, 'A1CD')
        call GroupEnumUnitsInArea(curGroup, x, y, 325, Condition(function FilterLivingEnemyNonStructureNonWard))
        if spirit != null then
            set spiritGroup = AllocationGroup(269)
            call GroupEnumUnitsInArea(spiritGroup, GetWidgetX(spirit), GetWidgetY(spirit), 325, Condition(function FilterLivingEnemyNonStructureNonWard))
            call GroupAddGroup(spiritGroup, curGroup)
            call DeallocateGroup(spiritGroup)
            set spiritGroup = null
        endif
        call GroupRemoveGroup(curGroup, prevGroup)
        call ForGroup(prevGroup, function OnRemoveAuraDebuff)
        if IsUnitDeath(owner) == false and not IsUnitBroken(owner) then
            call ForGroup(curGroup, function OnApplyAuraDebuff)
        endif
        call SaveGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP, curGroup)
        call DeallocateGroup(prevGroup)
        set trig = null
        set owner = null
        set prevGroup = null
        set spirit = null
        set curGroup = null
        return false
    endfunction

    // 自然秩序
    function NaturalOrderOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        call UnitAddPermanentAbility(owner, 'A1CQ')
        call TriggerRegisterTimerEvent(trig, .3, true)
        call TriggerAddCondition(trig, Condition(function OnAuraTick))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveGroupHandle(HY, h, HY_KEY_AFFECTED_GROUP, AllocationGroup(270))
        call SaveTriggerHandle(HY, GetHandleId(owner), HY_KEY_AURA_TRIG, trig)
        call SaveBoolean(HY, GetHandleId(owner), HY_KEY_AURA_INIT, true)
        set trig = null
        set owner = null
    endfunction

endscope
