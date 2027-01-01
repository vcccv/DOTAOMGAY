scope PermanentInvisibility

    globals
        private constant integer HT_KEY_OWNER = 0
        private constant integer OTHER_HT_KEY_CAN_INVIS = 23
    endglobals

    private function ResetInvisibilityAbility takes unit owner returns nothing
        local integer level
        if GetUnitAbilityLevel(owner, 'A30F') > 0 then
            call UnitRemoveAbility(owner, 'A30F')
            call UnitRemoveAbility(owner, 'A46I')
            set level = GetUnitAbilityLevel(owner, 'A00J')
            call UnitRemoveAbility(owner, 'A00J')
            call UnitAddPermanentAbility(owner, 'A00J')
            call SetUnitAbilityLevel(owner, 'A00J', level)
        endif
    endfunction

    private function OnInvisibilityCheck takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner

        if GetTriggerEventId() == EVENT_UNIT_SPELL_CAST then
            if GetSpellAbilityId() == 'A0K9' or IsAutocastOrb(GetSpellAbilityId()) then
                set owner = GetTriggerUnit()
                call SaveBoolean(OtherHashTable, GetHandleId(owner), OTHER_HT_KEY_CAN_INVIS, false)
                call ResetInvisibilityAbility(owner)
                set owner = null
            endif
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
            if GetAttacker() == LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER) then
                set owner = GetAttacker()
                call SaveBoolean(OtherHashTable, GetHandleId(owner), OTHER_HT_KEY_CAN_INVIS, false)
                call ResetInvisibilityAbility(owner)
                set owner = null
            endif
        else
            set owner = LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER)
            if GetUnitTypeId(owner) == 0 then
                call FlushChildHashtable(OtherHashTable, GetHandleId(owner))
                call FlushChildHashtable(ObjectHashTable, h)
                call DestroyTrigger(t)
            else
                if LoadBoolean(OtherHashTable, GetHandleId(owner), OTHER_HT_KEY_CAN_INVIS) and DXX(owner) then
                    if GetUnitAbilityLevel(owner, 'A30F') == 0 then
                        call UnitAddPermanentAbility(owner, 'A30F')
                    endif
                endif
            endif
        endif

        set t = null
        set owner = null
        return false
    endfunction

    function PermanentInvisibilityOnLearn takes nothing returns nothing
        local unit owner
        local trigger t
        local integer h

        call L6X(GetTriggerUnit())
        // Preserved early return from war3map.j (original //if not Mode__RearmCombos then guard commented out)
        set owner = null
        set t = null
        return

        set owner = GetTriggerUnit()
        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, .2, true)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_OWNER, owner)
        call SaveBoolean(OtherHashTable, GetHandleId(owner), OTHER_HT_KEY_CAN_INVIS, true)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterUnitEvent(t, owner, EVENT_UNIT_SPELL_CAST)
        call TriggerAddCondition(t, Condition(function OnInvisibilityCheck))

        set owner = null
        set t = null
    endfunction

endscope
