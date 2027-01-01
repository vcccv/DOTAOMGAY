scope FormlessCopy

    // 始、次、继、终末 A40K/A40L/A40M/A40N 共用复制、升级和回收逻辑
    private function RemoveExtraAbilities takes unit u returns nothing
        return
        call UnitRemoveAbility(u,'A13D')
        call UnitRemoveAbility(u,'A21J')
        call UnitRemoveAbility(u,'A1QV')
        call UnitRemoveAbility(u,'A1TU')
        call UnitRemoveAbility(u,SPIRITS_IN_ABILITY_ID)
        call UnitRemoveAbility(u,SPIRITS_OUT_ABILITY_ID)
        call UnitRemoveAbility(u,'A1NH')
        call UnitRemoveAbility(u,'A20N')
        call UnitRemoveAbility(u,'A1Z2')
        call UnitRemoveAbility(u,'A1Z3')
        call UnitRemoveAbility(u,'A205')
        call UnitRemoveAbility(u,'A1VU')
        call UnitRemoveAbility(u,'A0GC')
        call UnitRemoveAbility(u,'A24E')
        call UnitRemoveAbility(u,'A0RT')
        call UnitRemoveAbility(u,'A1RA')
        call UnitRemoveAbility(u,'A0HA')
        call UnitRemoveAbility(u,'A0SA')
        call UnitRemoveAbility(u,'A121')
        call UnitRemoveAbility(u,'A1WF')
        call UnitRemoveAbility(u,'A02T')
        call UnitRemoveAbility(u,'A1S9')
        call UnitRemoveAbility(u,'A21H')
        call UnitRemoveAbility(u,'A1MN')
        call UnitRemoveAbility(u,'A06K')
        call UnitRemoveAbility(u,'A0NE')
        call UnitRemoveAbility(u,'A0MP')
    endfunction

    private function OnCleanupTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit u = LoadUnitHandle(HY, h, 0)
        local integer abilityId = LoadInteger(HY, h, 1)
        local integer hu = GetHandleId(u)
        local integer c = LoadInteger(HY, h, 100) + 1
        local integer slot
        if c == 240 or abilityId =='DRKN' or abilityId =='DRKU' or abilityId =='A29J' then
            if LoadInteger(ObjectHashTable, hu,'A40K') != abilityId and LoadInteger(ObjectHashTable, hu,'A40K'+ 1) != abilityId and LoadInteger(ObjectHashTable, hu,'A40K'+ 2) != abilityId and LoadInteger(ObjectHashTable, hu,'A40K'+ 3) != abilityId then
                call UnitRemoveAbility(u, abilityId)
                set slot = LoadInteger(HY, h, 2)
                if (LoadBoolean(ObjectHashTable, hu,'A40K'+ slot)) then
                    call RemoveSavedBoolean(ObjectHashTable, hu,'A40K'+ slot)
                endif
            endif
            call FlushChildHashtable(HY, h)
            call PauseTimer(t)
            call DestroyTimer(t)
        else
            call SaveInteger(HY, h, 100, c)
            if LoadInteger(ObjectHashTable, hu,'A40K') != abilityId and LoadInteger(ObjectHashTable, hu,'A40K'+ 1) != abilityId and LoadInteger(ObjectHashTable, hu,'A40K'+ 2) != abilityId and LoadInteger(ObjectHashTable, hu,'A40K'+ 3) != abilityId then
                call SetPlayerAbilityAvailable(GetOwningPlayer(u), abilityId, false)
            endif
        endif
        set t = null
        set u = null
    endfunction

    private function EndCopy takes unit u, integer abilityId, integer slot returns nothing
        local timer t = CreateTimer()
        call TimerStart(t, .5, true, function OnCleanupTick)
        call SetPlayerAbilityAvailable(GetOwningPlayer(u), abilityId, false)
        call SaveUnitHandle(HY, GetHandleId(t), 0, u)
        call SaveInteger(HY, GetHandleId(t), 1, abilityId)
        call SaveInteger(HY, GetHandleId(t), 2, slot)
        call SaveInteger(ObjectHashTable, GetHandleId(u),'A40K'+ slot, 0)
        call RemoveExtraAbilities(u)
        set t = null
    endfunction

    private function OnCopyEvent takes nothing returns nothing
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit u = null
        local integer level = LoadInteger(HY, h, 2)
        local integer i = LoadInteger(HY, h, 3)
        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST and GetSpellAbilityId() == LoadInteger(HY, h, 0) then
            set i = i + 1
            if i >= LoadInteger(HY, h, 4) then
                set u = LoadUnitHandle(HY, h, 0)
                call EndCopy(u, LoadInteger(HY, h, 0), LoadInteger(HY, h, 1))
                call UnitRemoveAbility(u, LoadInteger(HY, h, 1) +'A40O')
                call SetPlayerAbilityAvailable(GetOwningPlayer(u), LoadInteger(HY, h, 0), false)
                set u = null
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                call SaveInteger(HY, h, 3, i)
            endif
        else
            set u = LoadUnitHandle(HY, h, 0)
            if GetUnitAbilityLevel(u,'A40S'+ LoadInteger(HY, h, 1)) != GetUnitAbilityLevel(u, LoadInteger(HY, h, 0)) then
                call UnitSetAbilityLevelWhenAlive(u, LoadInteger(HY, h, 0), GetUnitAbilityLevel(u,'A40S'+ LoadInteger(HY, h, 1)))
            endif
            set u = null
        endif
        set t = null
    endfunction

    private function GrantCopy takes unit u, integer playerSlot, integer slot, integer level returns nothing
        local trigger t = null
        local integer h
        if not UnitAddPermanentAbility(u, HeroSkill_BaseId[PlayerSkillIndices[playerSlot]]) and GetUnitAbilityLevel(u, HeroSkill_BaseId[PlayerSkillIndices[playerSlot]]) == 0 then
            return
        endif
        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(t, Condition(function OnCopyEvent))
        call SaveUnitHandle(HY, h, 0, u)
        call SaveInteger(HY, h, 0, HeroSkill_BaseId[PlayerSkillIndices[playerSlot]])
        call UnitSetAbilityLevelWhenAlive(u, HeroSkill_BaseId[PlayerSkillIndices[playerSlot]], level)
        call SetPlayerAbilityAvailable(GetOwningPlayer(u), HeroSkill_BaseId[PlayerSkillIndices[playerSlot]], true)
        call SaveInteger(ObjectHashTable, GetHandleId(u),'A40K'+ slot, HeroSkill_BaseId[PlayerSkillIndices[playerSlot]])
        call SaveInteger(HY, h, 1, slot)
        call SaveInteger(HY, h, 2, level)
        if CheckSkillOrderIdByIndex(GetSkillIndexByBaseId(playerSlot),-1, "metamorphosis", null) then
            call SaveBoolean(ObjectHashTable, GetHandleId(u),'A40K'+ slot, true)
        endif
        if slot == 3 then
            call SaveInteger(HY, h, 4, level)
        else
            call SaveInteger(HY, h, 4, level + 1)
        endif
        if (slot == 3 and level < 3) or(slot < 3 and level < 4) then
            call TriggerRegisterTimerEvent(t, 1, true)
        endif
        call UnitAddPermanentAbility(u, slot +'A40O')
        set t = null
    endfunction

    private function CanCopy takes unit u, integer abilId, integer skillIndex returns boolean
        local integer i = GetPlayerId(GetOwningPlayer(u))
        local integer xx
        local integer k
        if IsFormlessHeroSkill(abilId) or IsAutocastOrb(abilId) or LNX(abilId) then
            return false
        endif
        if abilId =='A3FQ' or abilId =='A3FJ' or abilId ==ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID or abilId =='A0G8' or abilId =='A07U' or abilId =='A38E' or abilId =='A0A5' or abilId =='A0AG' or abilId =='QM01' or abilId =='A0BE' or abilId == SHADOWRAZE_Z_ABILITY_ID or abilId =='A0NS' or abilId =='A0H9' or abilId =='A0NE' or abilId =='A32E' or abilId =='A21F' or abilId =='A1S4' or abilId =='A1NA' or abilId =='A2QM' or abilId =='A2TJ' or abilId =='A2QI' or abilId =='A2TI' or abilId =='A06K' or abilId =='A1T8' or abilId =='A28Q' or abilId =='A1TB' or abilId =='A0MQ' or abilId =='A2O2' or abilId =='A0OO' or abilId =='A14O' or abilId =='A1EA' or abilId =='QB03' or abilId =='A27H' or abilId =='A2JR' or abilId =='Z234' or abilId =='A0WQ' or abilId =='A1C0' or abilId =='A0MP' or abilId =='A01Y' or abilId =='A32Z' or abilId =='A0SW' or abilId =='A0LV' or abilId == WHIRLING_AXES_RANGED_ABILITY_ID or abilId =='A40B' or abilId =='A418' or abilId =='A0ES' then
            return false
        endif
        set xx = 1
        loop
            if HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + xx]]== abilId or CheckSkillOrderIdByIndex(skillIndex, PlayerSkillIndices[i * MAX_SKILL_SLOTS + xx], null, null) then
                return false
            endif
            set xx = xx + 1
        exitwhen xx > 6
        endloop
        if CheckSkillOrderIdByIndex(skillIndex,-1, "metamorphosis", null) and(IsUnitMetamorphosis(u) or LoadBoolean(ObjectHashTable, GetHandleId(u),'A40K') or LoadBoolean(ObjectHashTable, GetHandleId(u),'A40K'+ 1) or LoadBoolean(ObjectHashTable, GetHandleId(u),'A40K'+ 2) or LoadBoolean(ObjectHashTable, GetHandleId(u),'A40K'+ 3)) then
            return false
        endif
        if (LoadInteger(ObjectHashTable, GetHandleId(u),'A40K') == abilId or LoadInteger(ObjectHashTable, GetHandleId(u),'A40K'+ 1) == abilId or LoadInteger(ObjectHashTable, GetHandleId(u),'A40K'+ 2) == abilId or LoadInteger(ObjectHashTable, GetHandleId(u),'A40K'+ 3) == abilId) then
            return false
        endif
        return true
    endfunction

    function FormlessCopyOnSpellEffect takes nothing returns nothing
        local integer i = 0
        local integer iu = 0
        local integer array a
        local integer array b
        local integer k = 1
        local integer xx = 0
        local unit u = GetTriggerUnit()
        local integer playerId = GetPlayerId(GetOwningPlayer(u))
        local integer slot = GetSpellAbilityId()-'A40K'
        local integer chosen = 0
        local integer c = 0
        if k == playerId then
            set k = 2
        endif
        loop
            set xx = 1
            loop
                if PlayerSkillIndices[k * MAX_SKILL_SLOTS + xx]!= 0 then
                    if HeroSkill_IsPassive[PlayerSkillIndices[k * MAX_SKILL_SLOTS + xx]]== false and CanCopy(u, HeroSkill_BaseId[PlayerSkillIndices[k * MAX_SKILL_SLOTS + xx]], PlayerSkillIndices[k * MAX_SKILL_SLOTS + xx]) then
                        if xx == 4 or xx == 6 then
                            set b[iu] = k * MAX_SKILL_SLOTS + xx
                            set iu = iu + 1
                        else
                            set a[i] = k * MAX_SKILL_SLOTS + xx
                            set i = i + 1
                        endif
                    endif
                endif
                set xx = xx + 1
            exitwhen xx > MAX_SKILL_SLOTS
            endloop
            set k = k + 1
            if k == playerId then
                set k = k + 1
            endif
            if k == 6 then
                set k = 7
            endif
        exitwhen k > 11
        endloop
        if slot == 3 then
            if iu > 0 then
                set chosen = b[GetRandomInt(0, iu -1)]
            endif
        else
            if i > 0 then
                set chosen = a[GetRandomInt(0, i -1)]
            endif
        endif
        if chosen == 0 then
            call InterfaceErrorForPlayer(GetOwningPlayer(u), "复制失败")
        else
            call GrantCopy(u, chosen, slot, GetUnitAbilityLevel(u, GetSpellAbilityId()))
        endif
        set u = null
    endfunction
    
    function FormlessSyncCopyLevel takes unit owner, integer abilityId, integer level returns nothing
        if abilityId >= 'A40K' and abilityId <= 'A40N' and GetUnitAbilityLevel(owner, abilityId + 8) > 0 then
            call UnitSetAbilityLevelWhenAlive(owner, abilityId + 8, level)
        endif
    endfunction

endscope
