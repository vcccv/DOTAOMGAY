scope TempestDouble

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_CLONE = 17
    endglobals

    private function OnRemoveClone takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit clone = LoadUnitHandle(HY, h, HY_KEY_CLONE)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call FlushChildHashtable(HY, GetHandleId(clone))
        call RemoveUnit(clone)
        set trig = null
        set clone = null
        return false
    endfunction

    private function OnHideClone takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit clone = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call FlushChildHashtable(HY, GetHandleId(clone))
        call ShowUnit(clone, false)
        set trig = null
        set clone = null
        return false
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit clone = LoadUnitHandle(HY, h, HY_KEY_CLONE)
        if GetTriggerEvalCount(trig) == 200 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call KillUnit(clone)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", GetUnitX(clone), GetUnitY(clone)))
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, clone)
            call TriggerRegisterTimerEvent(trig, 0, false)
            call TriggerAddCondition(trig, Condition(function OnHideClone))
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 3, false)
            call TriggerAddCondition(trig, Condition(function OnRemoveClone))
            call SaveUnitHandle(HY, h, HY_KEY_CLONE, clone)
        else
            call SuspendHeroXP(clone, true)
            call UnitModifySkillPoints(clone, -25)
        endif
        set trig = null
        set caster = null
        set clone = null
        return false
    endfunction

    // 风暴双雄
    function TempestDoubleOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit clone
        local integer level = GetUnitAbilityLevel(caster, 'A2M0')
        local integer idx = 0
        local item itm
        local integer placeholderItemId = 'I02M'
        local integer pid = GetPlayerId(GetOwningPlayer(caster))
        set QV = true
        call DisableTrigger(hChooseHeroTrigger)
        set clone = CreateUnit(GetOwningPlayer(caster), GetUnitTypeId(caster), GetUnitX(caster), GetUnitY(caster), 0)
        call EnableTrigger(hChooseHeroTrigger)
        call SetUnitVertexColorEx(clone, -1, -1, -1, 130)
        call SaveBoolean(HY, GetHandleId(clone), TempestHash, true)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", clone, "chest"))
        call SelectUnitAddForPlayer(clone, GetOwningPlayer(caster))
        call DisableTrigger(UnitManipulatItemTrig)
        loop
        exitwhen idx > 5
            if UnitItemInSlot(caster, idx) != null and GetItemTypeId(UnitItemInSlot(caster, idx)) != ItemRealId[Item_AegisOfTheImmortal] and GetItemTypeId(UnitItemInSlot(caster, idx)) != ItemRealId[Item_RefresherOrb] and GetItemTypeId(UnitItemInSlot(caster, idx)) != ItemRealId[Item_ObserverWard] and GetItemTypeId(UnitItemInSlot(caster, idx)) != ItemRealId[Item_SentryWard] and GetItemTypeId(UnitItemInSlot(caster, idx)) != ItemRealId[Item_SmokeOfDeceit] then
                set itm = CreateItem(GetItemTypeId(UnitItemInSlot(caster, idx)), 0, 0)
                if GetItemCharges(UnitItemInSlot(caster, idx)) > 0 then
                    call SetItemCharges(itm, GetItemCharges(UnitItemInSlot(caster, idx)))
                endif
                call UnitAddItem(clone, itm)
                call SetItemPlayer(itm, GetOwningPlayer(clone), false)
                if GetItemTypeId(itm) == ItemRealId[Item_DivineRapier_Original] or GetItemTypeId(itm) == ItemRealId[Item_DivineRapier_Free] or GetItemTypeId(itm) == ItemRealId[Item_GemOfTrueSight] then
                    call SetItemDropOnDeath(itm, false)
                endif
            else
                call UnitAddItem(clone, CreateItem(placeholderItemId, 0, 0))
            endif
            set idx = idx + 1
        endloop
        call EnableTrigger(UnitManipulatItemTrig)
        call SetHeroLevel(clone, GetHeroLevel(caster), false)
        set idx = 1
        loop
        exitwhen idx > GetUnitAbilityLevel(caster, 'Aamk')
            call SelectHeroSkill(clone, 'Aamk')
            set idx = idx + 1
        endloop
        set idx = 1
        loop
        exitwhen idx > GetUnitAbilityLevel(caster, 'A0NR')
            call SelectHeroSkill(clone, 'A0NR')
            set idx = idx + 1
        endloop
        call UnitAddPermanentAbility(clone, HeroSkill_Modify[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 1]])
        call UnitAddPermanentAbility(clone, HeroSkill_Modify[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 2]])
        call UnitAddPermanentAbility(clone, HeroSkill_Modify[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 3]])
        call UnitAddPermanentAbility(clone, HeroSkill_Modify[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4]])
        set idx = 1
        loop
        exitwhen idx > GetUnitAbilityLevel(caster, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 1]])
            call SelectHeroSkill(clone, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 1]])
            set idx = idx + 1
        endloop
        set idx = 1
        loop
        exitwhen idx > GetUnitAbilityLevel(caster, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 2]])
            call SelectHeroSkill(clone, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 2]])
            set idx = idx + 1
        endloop
        set idx = 1
        loop
        exitwhen idx > GetUnitAbilityLevel(caster, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 3]])
            call SelectHeroSkill(clone, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 3]])
            set idx = idx + 1
        endloop
        set idx = 1
        loop
        exitwhen idx > GetUnitAbilityLevel(caster, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4]])
            call SelectHeroSkill(clone, HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + 4]])
            set idx = idx + 1
        endloop
        call UnitRemoveAbility(clone, 'A2M0')
        call UnitModifySkillPoints(clone, -25)
        call SuspendHeroXP(clone, true)
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerRegisterDeathEvent(trig, clone)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_CLONE, clone)
        call SetWidgetLife(caster, GetWidgetLife(caster) * (1 - (.45 - 0.15 * level)))
        call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) * (1 - (.45 - 0.15 * level)))
        call SetWidgetLife(clone, GetWidgetLife(caster))
        call SetUnitState(clone, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA))
        set QV = false
        set caster = null
        set clone = null
        set trig = null
        set itm = null
    endfunction

endscope
